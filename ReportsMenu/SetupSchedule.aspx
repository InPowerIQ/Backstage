<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupSchedule.aspx.vb" Inherits="ReportsMenu_SetupSchedule" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input {
            width: 18px;
            height: 10px;
        }

        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td {
            padding-top: 2px;
            padding-bottom: 2px;
        }
    </style>
</head>
<body>
    <form id="frmSetupSchedule" runat="server">
        <telerik:RadScriptManager ID="rsmSetupSchedule" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupSchedule" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSetupSchedule" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                var BatchScheXML = "";
                var LeftClick = "N";
                var RightClick = "N";
                var SelRecord = "Y";
                var nextRowFlag = "Y";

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

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%=ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    if (grid == "rgSetupSchedule") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                    }
                }

                function rgSetupSchedule_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if ($find("<%= rgSetupSchedule.ClientID %>") != null) {
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        var decidedHt = browserWinHeight - 150;
                        decidedHt = decidedHt * 0.30;
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                $find("<%= rgSetupSchedule.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgSetupSchedule.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgSetupSchedule.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgSetupSchedule.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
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
                                    if ($find("rgSetupSchedule").GridDataDiv.clientWidth > 1000) {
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

                function pageLoad() {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    if (rgSetupSchedule.get_masterTableView().get_dataItems().length == 0) {
                        rgSetupSchedule.get_masterTableView().fireCommand("Filter", "");
                    }
                    BindEmptySetupSchedule();
                    BindEmptySchStatus();
                }


                function BindSetupSchedule() {
                    $find("<%= ralpSetupSchedule.ClientID %>").show("<%= tblSetupSchedule.ClientID %>");
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    var cbInactive = (document.getElementById("<%=cbInactive.ClientID%>").checked == true) ? "TRUE" : "FALSE";
                    var FilterExp = getFilterExpression();
                    DeleteNegativeIndexItem($find("<%= rgSetupSchedule.ClientID %>"));
                    PageMethods.GetScheduleReports(rgSetupSchedule.get_masterTableView().get_currentPageIndex(), rgSetupSchedule.get_masterTableView().get_pageSize(),
                        rgSetupSchedule.get_masterTableView().get_sortExpressions().toString(), FilterExp, cbInactive, GetScheduleReportsSuccess, GetScheduleReportsFailure);
                }

                function GetScheduleReportsSuccess(Result) {

                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>")
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgSetupSchedule.get_masterTableView().set_virtualItemCount(Result[0].RowCount);
                            rgSetupSchedule.get_masterTableView().set_dataSource(Result);
                            rgSetupSchedule.get_masterTableView().clearSelectedItems();
                            rgSetupSchedule.get_masterTableView().dataBind();
                            rgSetupSchedule_OnGridCreated($find("<%= rgSetupSchedule.ClientID %>"), '');
                            if (document.getElementById("<%= hfSchSelID.ClientID %>").value == "") {
                                rgSetupSchedule.get_masterTableView().selectItem(rgSetupSchedule.get_masterTableView().get_dataItems()[0].get_element());
                            }
                            else {
                                document.getElementById("<%= hfSchSelID.ClientID %>").value = "";
                            }
                        }
                        else {
                            $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptySchStatus();
                        BindEmptySetupSchedule();
                        $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                    }
                    $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                }

                function GetScheduleReportsFailure(Result) {
                    $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                    alert(Result.get_message());
                }


                function BindEmptySetupSchedule() {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    rgSetupSchedule.get_masterTableView().clearSelectedItems();
                    rgSetupSchedule.get_masterTableView().set_virtualItemCount(0);
                    rgSetupSchedule.get_masterTableView().set_dataSource(new Array())
                    rgSetupSchedule.get_masterTableView().dataBind();
                    rgSetupSchedule_OnGridCreated($find("<%= rgSetupSchedule.ClientID %>"), '');
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function SetupSch_OnClientClick(sender, args) {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    if (!rgSetupSchedule.get_batchEditingManager().get_currentlyEditedRow() && !rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == true) {
                        $find("<%= rwScheduleSave.ClientID %>").set_title("Add Schedule");
                        $find("<%= rwScheduleSave.ClientID %>").show();
                    }
                    else if (rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                    }
                    return false;
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    var filterRow = $telerik.$(rgSetupSchedule.get_element()).find(".rgFilterRow");
                    var grp_id = $telerik.findControl(filterRow[0], "rcbGroupfilter");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var report_code = $telerik.findControl(filterRow[0], "rcbReportNamefilter");
                    var bnk_acc_code = $telerik.findControl(filterRow[0], "rcbBankAccFilter");
                    var info = $telerik.findElement(filterRow[0], "info");
                    var pty_name = $telerik.findElement(filterRow[0], "pty_name");

                    var rep_des_code = $telerik.findControl(filterRow[0], "rcbDestTypefilter");
                    var fmt_code = $telerik.findControl(filterRow[0], "rcbOutputTypefilter");
                    var con_typ_code = $telerik.findElement(filterRow[0], "con_typ_code");
                    var inf_typ_code = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");

                    var sent_by = $telerik.findElement(filterRow[0], "sent_by");
                    var Repfreq = $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter");
                    var send_on_date = $telerik.findElement(filterRow[0], "send_on_date");
                    var email_subject = $telerik.findElement(filterRow[0], "email_subject");
                    var name = document.getElementById("rgSetupSchedule_ctl00_ctl02_ctl03_FilterTextBox_name");
                    var description = $telerik.findElement(filterRow[0], "description");

                    if (grp_id.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbGroupfilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbGroupfilter").clearItems();
                        $telerik.findControl(filterRow[0], "rcbBankAccFilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbBankAccFilter").clearItems();
                    }
                    if (report_code.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbReportNamefilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbReportNamefilter").clearItems();
                        $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter").clearItems();
                    }
                    if (bnk_acc_code.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbBankAccFilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbBankAccFilter").clearItems();
                    }

                    if (rep_des_code.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbDestTypefilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbDestTypefilter").clearItems();
                    }

                    if (fmt_code.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbOutputTypefilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbOutputTypefilter").clearItems();
                    }

                    if (Repfreq.get_value() == "") {
                        $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter").clearSelection();
                        $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter").clearItems();
                    }

                    if (grp_id.get_value() == "" && rep_loc_code.value == "" && report_code.get_value() == "" && bnk_acc_code.get_value() == "" && info.value == "" && pty_name.value == ""
                        && rep_des_code.get_value() == "" && fmt_code.get_value() == "" && con_typ_code.value == "" && inf_typ_code.value == "" && effective_date.value == "" && termination_date.value == ""
                        && sent_by.value == "" && Repfreq.get_value() == "" && send_on_date.value == "" && email_subject.value == "" && name.value == "" && description.value == "") {
                        BindEmptySetupSchedule();
                        BindEmptySchStatus();
                        if (sender != "")
                            alert("Please enter some criteria");
                    }
                    else {
                        var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID%>");
                        if (rgSetupSchedule.get_masterTableView().get_dataItems().length > 0) {
                            if (rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == true || rgSetupSchedule.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                BindSetupSchedule();
                            }
                        }
                        else {
                            BindSetupSchedule();
                        }
                    }
                    return false;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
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

                function getFilterExpression() {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    var filterRow = $telerik.$(rgSetupSchedule.get_element()).find(".rgFilterRow");

                    var grp_id = $telerik.findControl(filterRow[0], "rcbGroupfilter");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var report_id = $telerik.findControl(filterRow[0], "rcbReportNamefilter");
                    var bnk_acc_id = $telerik.findControl(filterRow[0], "rcbBankAccFilter");
                    var info = $telerik.findElement(filterRow[0], "info");
                    var pty_name = $telerik.findElement(filterRow[0], "pty_name");

                    var Des_id = $telerik.findControl(filterRow[0], "rcbDestTypefilter");
                    var fmt_id = $telerik.findControl(filterRow[0], "rcbOutputTypefilter");
                    var con_typ_code = $telerik.findElement(filterRow[0], "con_typ_code");
                    var inf_typ_code = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");

                    var sent_by = $telerik.findElement(filterRow[0], "sent_by");
                    var sch_rpt_frq_id = $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter");
                    var send_on_date = $telerik.findElement(filterRow[0], "send_on_date");
                    var email_subject = $telerik.findElement(filterRow[0], "email_subject");
                    var name = document.getElementById("rgSetupSchedule_ctl00_ctl02_ctl03_FilterTextBox_name");
                    var description = $telerik.findElement(filterRow[0], "description");

                    if (grp_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("grp_id", grp_id.get_value().trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (rep_loc_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("rep_loc_code", rep_loc_code.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("rep_loc_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (report_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("report_id", report_id.get_value().trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("report_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (bnk_acc_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("bnk_acc_id", bnk_acc_id.get_value().trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("bnk_acc_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (info.value != "") {
                        FilterExpressionQuery = getFilterQuery("info", info.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("info").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (pty_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("pty_name", pty_name.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("pty_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (Des_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("Des_id", Des_id.get_value().trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("rep_des_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (fmt_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("fmt_id", fmt_id.get_value().trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("fmt_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (con_typ_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("con_typ_code", con_typ_code.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("con_typ_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (inf_typ_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("inf_typ_code", inf_typ_code.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("inf_typ_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (effective_date.value != "") {
                        if (effective_date.value.indexOf("%") >= 0) {
                            FilterExpressionQuery = " TO_CHAR(effective_date,'MM-DD-YYYY') LIKE '" + effective_date.value + "'";
                        }
                        else {
                            if (effective_date.value.indexOf("-") < 0) {
                                if (effective_date.value.length >= 6) {
                                    effective_date.value = effective_date.value.substring(0, 2) + "-" + effective_date.value.substring(2, 4) + "-" + effective_date.value.substring(4);
                                }
                            }
                            if (effective_date.value.length == 10)
                                FilterExpressionQuery = " TO_DATE('" + new Date(effective_date.value).format("dd-MMM-yyyy") + "') BETWEEN q.effective_date AND q.effective_date ";
                            else
                                FilterExpressionQuery = " TO_DATE('" + new Date(effective_date.value).format("dd-MMM-yy") + "') BETWEEN q.effective_date AND q.effective_date ";
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (termination_date.value != "") {
                        if (termination_date.value.indexOf("%") >= 0) {
                            FilterExpressionQuery = " TO_CHAR(termination_date,'MM-DD-YYYY') LIKE '" + termination_date.value + "'";
                        }
                        else {
                            if (termination_date.value.indexOf("-") < 0) {
                                if (termination_date.value.length >= 6) {
                                    termination_date.value = termination_date.value.substring(0, 2) + "-" + termination_date.value.substring(2, 4) + "-" + termination_date.value.substring(4);
                                }
                            }
                            if (termination_date.value.length == 10)
                                FilterExpressionQuery = " TO_DATE('" + new Date(termination_date.value).format("dd-MMM-yyyy") + "') BETWEEN q.termination_date AND q.termination_date ";
                            else
                                FilterExpressionQuery = " TO_DATE('" + new Date(termination_date.value).format("dd-MMM-yy") + "') BETWEEN q.termination_date AND q.termination_date ";
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (sent_by.value != "") {
                        FilterExpressionQuery = getFilterQuery("sent_by", sent_by.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("sent_by").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (sch_rpt_frq_id.get_value() != "") {
                        FilterExpressionQuery = getFilterQuery("sch_rpt_frq_id", sch_rpt_frq_id.get_value(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("Repfreq").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (send_on_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("send_on_date", send_on_date.value, rgSetupSchedule.get_masterTableView().getColumnByUniqueName("send_on_date").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (email_subject.value != "") {
                        FilterExpressionQuery = getFilterQuery("email_subject", email_subject.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("email_subject").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (name.value != "") {
                        FilterExpressionQuery = getFilterQuery("name", name.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (description.value != "") {
                        FilterExpressionQuery = getFilterQuery("description", description.value.trim(), rgSetupSchedule.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }

                function lbClear_OnClientClick(sender, args) {
                    var grid = $find("<%= rgSetupSchedule.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        if (grid.get_masterTableView().get_dataItems().length > 0) {
                            if (grid.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "rcbGroupfilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbGroupfilter").clearSelection();
                        $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                        $telerik.findElement(filterRow[0], "rcbReportNamefilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbReportNamefilter").clearSelection();
                        $telerik.findElement(filterRow[0], "rcbBankAccFilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbBankAccFilter").clearSelection();
                        $telerik.findElement(filterRow[0], "info").value = "";
                        $telerik.findElement(filterRow[0], "pty_name").value = "";
                        $telerik.findElement(filterRow[0], "rcbDestTypefilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbDestTypefilter").clearSelection();
                        $telerik.findElement(filterRow[0], "rcbOutputTypefilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbOutputTypefilter").clearSelection();
                        $telerik.findElement(filterRow[0], "con_typ_code").value = "";
                        $telerik.findElement(filterRow[0], "inf_typ_code").value = "";
                        $telerik.findElement(filterRow[0], "sent_by").value = "";
                        $telerik.findElement(filterRow[0], "effective_date").value = "";
                        $telerik.findElement(filterRow[0], "termination_date").value = "";
                        $telerik.findElement(filterRow[0], "rcbRunFrequencyfilter").value = "";
                        $telerik.findControl(filterRow[0], "rcbRunFrequencyfilter").clearSelection();
                        $telerik.findElement(filterRow[0], "send_on_date").value = "";
                        $telerik.findElement(filterRow[0], "email_subject").value = "";
                        document.getElementById("rgSetupSchedule_ctl00_ctl02_ctl03_FilterTextBox_name").value = "";
                        $telerik.findElement(filterRow[0], "description").value = "";
                        grid.get_masterTableView().get_filterExpressions().clear();

                        var childgrid = $find("<%= rgSchStatus.ClientID %>");
                        var filterChildRow = $telerik.$(childgrid.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterChildRow[0], "Sent_Date").value = "";
                        $telerik.findElement(filterChildRow[0], "Sent_status").value = "";
                        $telerik.findElement(filterChildRow[0], "Sent_type").value = "";
                        $telerik.findElement(filterChildRow[0], "Bill_status").value = "";
                        $telerik.findElement(filterChildRow[0], "Sent_id").value = "";
                        $telerik.findElement(filterChildRow[0], "Period_from").value = "";
                        $telerik.findElement(filterChildRow[0], "Period_to").value = "";
                        $telerik.findElement(filterChildRow[0], "Sent_to").value = "";
                        $telerik.findElement(filterChildRow[0], "Sch_txn_id").value = "";
                        childgrid.get_masterTableView().get_filterExpressions().clear();

                        BindEmptySchStatus();
                        BindEmptySetupSchedule();
                        return false;
                    }
                }

                function rgSetupSchedule_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID%>");
                        if (rgSetupSchedule.get_masterTableView().get_dataItems().length > 0) {
                            if (rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == true || rgSetupSchedule.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                rbGetRecord_OnClientClicking('', '');
                            }
                        }
                    }
                }

                function rcbDestType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbOutputType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["allow_pdf_flag"] = document.getElementById(sender.get_id().replace("fmt_code_rcbOutputType", "allow_pdf_flag_hfAllowPdf")).value;
                    args.get_context()["allow_excel_flag"] = document.getElementById(sender.get_id().replace("fmt_code_rcbOutputType", "allow_excel_flag_hfAllowExcel")).value;
                }

                function rcbOptType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["allow_pdf_flag"] = document.getElementById("<%= hfPdfFlag.ClientID%>").value;
                    args.get_context()["allow_excel_flag"] = document.getElementById("<%= hfExcelFlag.ClientID%>").value;
                }

                function rcbRunFreq_OnClientItemsRequesting(sender, args) {
                    var rcbReportName = document.getElementById(sender.get_id().replace("Repfreq_rcbRunFrequency", "report_id_hfreportid"));
                    if (rcbReportName.value != "") {
                        args.get_context()["report_id"] = rcbReportName.value;
                    }
                    else {
                        args.get_context()["report_id"] = "";
                    }
                }

                function rcbComboBox_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbReportName_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                // Event for Group in Filter Template
                function rcbGroupFilter_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                    args.get_context()["additionalWhere"] = " AND EXISTS ( SELECT 1 FROM reporting_locations rl JOIN contacts c ON ( rl.rep_loc_id = c.rep_loc_id ) WHERE rl.grp_id = g.grp_id ) ";
                }

                function rcbBnkAccount_OnClientItemsRequesting(sender, args) {
                    args.get_context()["GrpNum"] = $telerik.findElement($find("<%= rgSetupSchedule.ClientID %>").get_element(), "lblGrpNum").innerHTML;
                }

                var reportnameid = "";
                function rcbRptName_OnClientDropDownClosed(sender, args) {
                    var rcbRepfreq = $find(sender.get_id().replace("report_code_rcbReportName", "Repfreq_rcbRunFrequency"));
                    var rcbOutputType = $find(sender.get_id().replace("report_code_rcbReportName", "fmt_code_rcbOutputType"));
                    if (sender.get_value() == "") {
                        sender.set_text("");
                        rcbRepfreq.clearSelection();
                        rcbRepfreq.clearItems();
                        reportnameid = sender.get_value();
                    }
                    else {
                        if (sender.get_value() != document.getElementById(sender.get_id().replace("report_code_rcbReportName", "report_id_hfreportid")).value) {
                            rcbRepfreq.clearSelection();
                            rcbRepfreq.clearItems();
                            rcbOutputType.clearSelection();
                            rcbOutputType.clearItems();
                            document.getElementById(sender.get_id().replace("report_code_rcbReportName", "report_id_hfreportid")).value = sender.get_value();
                            reportnameid = sender.get_value();
                            document.getElementById(sender.get_id().replace("report_code_rcbReportName", "allow_pdf_flag_hfAllowPdf")).value = sender.get_selectedItem().get_attributes().getAttribute("allow_pdf_flag");
                            document.getElementById(sender.get_id().replace("report_code_rcbReportName", "allow_excel_flag_hfAllowExcel")).value = sender.get_selectedItem().get_attributes().getAttribute("allow_excel_flag");
                        }
                    }
                }

                function rcbBnkAccount_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("bnk_acc_code_rcbBnkAccount", "bnk_acc_id_hfbnkaccid")).value = sender.get_value();
                    }
                    else {
                        sender.set_text("");
                        document.getElementById(sender.get_id().replace("bnk_acc_code_rcbBnkAccount", "bnk_acc_id_hfbnkaccid")).value = "";
                    }
                }

                function rcbDestType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("rep_des_code_rcbDestType", "des_id_hfdesid")).value = sender.get_value();
                    }
                    else {
                        sender.set_text("");
                        document.getElementById(sender.get_id().replace("rep_des_code_rcbDestType", "des_id_hfdesid")).value = "";
                    }
                }

                function rcbOutputType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("fmt_code_rcbOutputType", "fmt_id_hffmtid")).value = sender.get_value();
                    }
                    else {
                        sender.set_text("");
                        document.getElementById(sender.get_id().replace("fmt_code_rcbOutputType", "fmt_id_hffmtid")).value = "";
                    }
                }

                function rcbRunFrequency_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("Repfreq_rcbRunFrequency", "sch_rpt_frq_id_hfschrptfrqid")).value = sender.get_value();
                    }
                    else {
                        sender.set_text("");
                        document.getElementById(sender.get_id().replace("Repfreq_rcbRunFrequency", "sch_rpt_frq_id_hfschrptfrqid")).value = "";
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbRepLoc").set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactinfo").set_value(sender.get_selectedItem().get_attributes().getAttribute("info"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReceipientName").set_value(sender.get_selectedItem().get_attributes().getAttribute("FullName"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").set_value(sender.get_selectedItem().get_attributes().getAttribute("con_typ_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").set_value(sender.get_selectedItem().get_attributes().getAttribute("inf_typ_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbGroup").set_value(sender.get_selectedItem().get_attributes().getAttribute("GrpName"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReportingLocation").set_value(sender.get_selectedItem().get_attributes().getAttribute("RepDesc"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearItems();
                    }
                }


                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbRepLoc").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactinfo").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReceipientName").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbGroup").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReportingLocation").set_value("");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearItems();
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbRprtName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearItems();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearItems();
                    }
                }

                function rcbRprtName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearItems();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearSelection();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearItems();
                        document.getElementById("<%= hfPdfFlag.ClientID%>").value = "";
                        document.getElementById("<%= hfExcelFlag.ClientID%>").value = "";
                    }
                    else {
                        document.getElementById("<%= hfPdfFlag.ClientID%>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_pdf_flag");
                        document.getElementById("<%= hfExcelFlag.ClientID%>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_excel_flag");
                    }
                }

                function rcbBankAcc_OnClientItemsRequesting(sender, args) {
                    if ($find("<%= rcbGroup.ClientID %>").get_value() != "") {
                        args.get_context()["GrpNum"] = $find("<%= rcbGroup.ClientID %>").get_text();
                    }
                    else {
                        args.get_context()["GrpNum"] = "";
                    }
                }

                function rcbRunFrequency_OnClientItemsRequesting(sender, args) {
                    if ($find("<%= rcbRprtName.ClientID %>").get_value() != "") {
                        args.get_context()["report_id"] = $find("<%= rcbRprtName.ClientID %>").get_value();
                    }
                    else {
                        args.get_context()["report_id"] = "";
                    }
                }

                function rcbGroup_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        if (selectedItem.getDataKeyValue("con_con_id") != null) {
                            sender.control.set_text(selectedItem.getDataKeyValue("grp_num"));
                            sender.control.set_value(selectedItem.getDataKeyValue("con_con_id"));
                            $find(sender.id.replace("rcbGroup", "rtbRepLoc")).set_value(selectedItem.getDataKeyValue("rep_loc_code"));
                            $find(sender.id.replace("rcbGroup", "rtbContactType")).set_value(selectedItem.getDataKeyValue("con_typ_code"));
                            $find(sender.id.replace("rcbGroup", "rtbContactMethod")).set_value(selectedItem.getDataKeyValue("inf_typ_code"));
                            $find(sender.id.replace("rcbGroup", "rtbContactinfo")).set_value(selectedItem.getDataKeyValue("info"));
                            $find(sender.id.replace("rcbGroup", "rtbReceipientName")).set_value(selectedItem.getDataKeyValue("pty_name"));
                            $find(sender.id.replace("rcbGroup", "rtbGroup")).set_value(selectedItem.getDataKeyValue("name"));
                            $find(sender.id.replace("rcbGroup", "rtbReportingLocation")).set_value(selectedItem.getDataKeyValue("description"));
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rcbRprtName_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(selectedItem.getDataKeyValue("report_code"));
                        sender.control.set_value(selectedItem.getDataKeyValue("report_id"));
                        sender.control.hideDropDown();
                        eve.preventDefault();
                    }
                }

                function rcbBankAcc_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        if (selectedItem.getDataKeyValue("bnk_acc_id") != null) {
                            sender.control.set_text(selectedItem.getDataKeyValue("bnk_acc_code"));
                            sender.control.set_value(selectedItem.getDataKeyValue("bnk_acc_id"));
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rcbDestiType_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(selectedItem.getDataKeyValue("rep_des_code"));
                        sender.control.set_value(selectedItem.getDataKeyValue("des_id"));
                        sender.control.hideDropDown();
                        eve.preventDefault();
                    }
                }

                function rcbOutput_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(selectedItem.getDataKeyValue("fmt_code"));
                        sender.control.set_value(selectedItem.getDataKeyValue("fmt_id"));
                        sender.control.hideDropDown();
                        eve.preventDefault();
                    }
                }

                function rtbSentByWin_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        sender.control.set_value(selectedItem.getDataKeyValue("sent_by"));
                        eve.preventDefault();
                    }
                }

                function diEffDate_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        sender.control.set_selectedDate(new Date(selectedItem.getDataKeyValue("effective_date")));
                        eve.preventDefault();
                    }
                }

                function diTermDate_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        if (selectedItem.getDataKeyValue("termination_date") == null)
                            sender.control.clear();
                        else
                            sender.control.set_selectedDate(new Date(selectedItem.getDataKeyValue("termination_date")));
                        eve.preventDefault();
                    }
                }

                function rntbSendOnDateWin_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        if (selectedItem.getDataKeyValue("send_on_date") == null)
                            sender.control.set_value("");
                        else
                            sender.control.set_value(selectedItem.getDataKeyValue("send_on_date"));
                        eve.preventDefault();
                    }
                }

                function rcbRunFreq_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];

                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        sender.control.set_text(selectedItem.getDataKeyValue("Repfreq"));
                        sender.control.set_value(selectedItem.getDataKeyValue("sch_rpt_frq_id"));
                        sender.control.hideDropDown();
                        eve.preventDefault();
                    }
                }

                function rtbEmailSubject_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        if (selectedItem.getDataKeyValue("email_subject") == null)
                            sender.control.set_value("");
                        else
                            sender.control.set_value(selectedItem.getDataKeyValue("email_subject"));
                        eve.preventDefault();
                    }
                }

                function rbSchSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("VgSetupSchedule")) {
                        args.set_cancel(true);
                    }
                    else {
                        var DestCode = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").get_text();
                        var InfTypCode = $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").get_value();
                        var ConMethod = $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").get_value();

                        if (ConMethod == "") {
                            alert("Please check the Contact Method");
                            args.set_cancel(true);
                        }
                        else if (DestCode != ConMethod) {
                            alert("Report Destination type and contact method is mismatched");
                            args.set_cancel(true);
                        }
                    }
                }

                function rbSchSave_OnClientClicked(sender, args) {
                    var TermDate = "";
                    var Sent_by = "";
                    var Send_on_date = "";
                    var con_inf_id = "";
                    var Email_sub = "";
                    var Sch_Rpt_Fre_Id = "";
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();

                    var EffDate = $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpEffectiveDate").get_selectedDate().format("dd-MMM-yyyy");

                    if ($find("<%= rwScheduleSave.ClientID %>" + "_C_rdpTerminationDate").get_selectedDate() != null) {
                        TermDate = $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpTerminationDate").get_selectedDate().format("dd-MMM-yyyy");
                    }

                    if ($find("<%= rwScheduleSave.ClientID %>" + "_C_rtbSentByWin").get_value() != "") {
                        Sent_by = $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbSentByWin").get_value().toUpperCase();
                    }

                    if ($find("<%= rwScheduleSave.ClientID %>" + "_C_rntbSendOnDate").get_value() != "") {
                        Send_on_date = $find("<%= rwScheduleSave.ClientID %>" + "_C_rntbSendOnDate").get_value();
                    }

                    if ($find("<%= rwScheduleSave.ClientID %>" + "_C_rtbEmailSub").get_value() != "") {
                        Email_sub = $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbEmailSub").get_value();
                    }

                    var Report_id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").get_value();
                    var Fmt_id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").get_value();
                    var con_con_id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").get_value();
                    var Des_id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").get_value();
                    var Bnk_Acc_id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").get_value();
                    var Sch_Rpt_Fre_Id = $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").get_value();
                    var CC_Sender_Flag = (document.getElementById("<%= cbsendCC.ClientID %>").checked == true) ? "Y" : "N";
                    var Rep_Loc_Flag = (document.getElementById("<%= cbRepLoc.ClientID %>").checked == true) ? "Y" : "N";
                    var Bill_Status_Flag = (document.getElementById("<%= cbSendNew.ClientID %>").checked == true) ? "Y" : "N";
                    document.getElementById("<%= hfSchSelID.ClientID %>").value = "";
                    PageMethods.ManageSetupSch("", EffDate, TermDate, Sent_by, Send_on_date, Report_id, Fmt_id, con_con_id, Des_id, con_inf_id, Email_sub.toUpperCase(), Bnk_Acc_id, Sch_Rpt_Fre_Id, CC_Sender_Flag, Rep_Loc_Flag, Bill_Status_Flag, ManageSetupSchSuccess, ManageSetupSchFailure)
                }

                function ManageSetupSchSuccess(Result) {
                    if (Result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwScheduleSave.ClientID %>").close();
                        document.getElementById("<%= hfSchSelID.ClientID %>").value = Result.split("|")[1];
                        rbGetRecord_OnClientClicking('', '');
                    }
                    else {
                        if (Result.split("|")[0] == "ERROR") {
                            alert(Result.split("|")[1]);
                        }
                    }
                }

                function ManageSetupSchFailure(Result) {
                    alert(Result.get_message());
                }

                function rwScheduleSave_OnClientClose(sender, args) {
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbRepLoc").set_value("");
                    document.getElementById("<%= cbRepLoc.ClientID %>").checked = false;
                    document.getElementById("<%= cbSendNew.ClientID %>").checked = false;
                    document.getElementById("<%= cbsendCC.ClientID %>").checked = false;
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactinfo").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReceipientName").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpEffectiveDate").set_selectedDate("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpTerminationDate").set_selectedDate("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbSentByWin").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").set_text("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").clearItems();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rntbSendOnDate").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbEmailSub").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbGroup").set_value("");
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReportingLocation").set_value("");
                }

                function rbSchCancel_OnClientClicked(sender, args) {
                    $find("<%= rwScheduleSave.ClientID %>").close();
                }

                var StatusPannel = "";
                function BindScheduleStatus() {
                    if ($find("<%= rgSetupSchedule.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        if (StatusPannel == "") {
                            StatusPannel = "<%= tblSetupSchedule.ClientID %>";
                        }
                        $find("<%= ralpSetupSchedule.ClientID %>").show(StatusPannel);
                        var rgSchStatus = $find("<%= rgSchStatus.ClientID %>").get_masterTableView();
                        PageMethods.GetSchStatus($find("<%= rgSetupSchedule.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sch_rep_id"),
                            rgSchStatus.get_currentPageIndex(), rgSchStatus.get_pageSize(), rgSchStatus.get_sortExpressions().toString(),
                            rgSchStatus.get_filterExpressions().toList(), GetSchStatusSuccess, GetSchStatusFailure);
                    }
                }

                function GetSchStatusSuccess(Result) {
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            var rgSchStatus = $find("<%= rgSchStatus.ClientID %>").get_masterTableView();
                            rgSchStatus.set_virtualItemCount(Result[0].RowCount);
                            rgSchStatus.set_dataSource(Result);
                            rgSchStatus.dataBind();
                            rgSchStatus.selectItem(rgSchStatus.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                        $find("<%= ralpSetupSchedule.ClientID %>").hide(StatusPannel);
                    }
                    else {
                        BindEmptySchStatus();
                    }
                    rgSchStatus_OnGridCreated($find("<%= rgSchStatus.ClientID %>"), '')
                    if (StatusPannel != "") {
                        $find("<%= ralpSetupSchedule.ClientID %>").hide(StatusPannel);
                        StatusPannel = "";
                    }
                }

                function GetSchStatusFailure(Result) {
                    $find("<%= ralpSetupSchedule.ClientID %>").hide(StatusPannel);
                    StatusPannel = "";
                    alert(Result.get_message());
                }

                function BindEmptySchStatus() {
                    var rgSchStatus = $find("<%= rgSchStatus.ClientID %>").get_masterTableView()
                    rgSchStatus.set_virtualItemCount(0);
                    rgSchStatus.set_dataSource(new Array())
                    rgSchStatus.dataBind();
                    rgSchStatus_OnGridCreated($find("<%= rgSchStatus.ClientID %>"), '')
                    rgSchStatus.clearSelectedItems();
                }

                function rgSetupSchedule_OnRowSelecting(sender, args) {
                    if (sender.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        if (args.get_gridDataItem().get_dataItem() == null) {
                            SelRecord = "N";
                        }
                        else {
                            SelRecord = "Y";
                        }
                    }
                    else {
                        SelRecord = "Y";
                    }
                }

                function rgSetupSchedule_OnRowSelected(sender, args) {
                    if (SelRecord == "Y") {
                        BindScheduleStatus();
                    }
                    else {
                        BindEmptySchStatus();
                    }
                }

                function rgSetupSchedule_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["sch_rep_id"] == document.getElementById("<%= hfSchSelID.ClientID %>").value) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                    var cbreplocflag = args.get_item().findElement("cbreplocflag");
                    if (cbreplocflag != null) {
                        if (args.get_dataItem()["rep_by_loc_flg"] == true) {
                            cbreplocflag.checked = true;
                        }
                        else {
                            cbreplocflag.checked = false;
                        }
                    }
                    var cbbillflag = args.get_item().findElement("cbbillflag");
                    if (cbbillflag != null) {
                        if (args.get_dataItem()["bill_status_flg"] == true) {
                            cbbillflag.checked = true;
                        }
                        else {
                            cbbillflag.checked = false;
                        }
                    }
                    var lblbankAccount = args.get_item().findElement("lblbankAccount");
                    if (args.get_dataItem()["bnk_acc_code"] != null) {
                        lblbankAccount.innerHTML = args.get_dataItem()["bnk_acc_code"];
                    }
                    else {
                        lblbankAccount.innerHTML = "";
                    }
                    var lblbnkaccIDVal = args.get_item().findElement("lblbnkaccIDVal");
                    if (args.get_dataItem()["bnk_acc_id"] != null) {
                        lblbnkaccIDVal.innerHTML = args.get_dataItem()["bnk_acc_id"];
                    }
                    else {
                        lblbnkaccIDVal.innerHTML = "";
                    }
                    var lblGrpNum = args.get_item().findElement("lblGrpNum");
                    if (args.get_dataItem()["grp_num"] != null) {
                        lblGrpNum.innerHTML = args.get_dataItem()["grp_num"];
                    }
                    else {
                        lblGrpNum.innerHTML = "";
                    }
                    var lblConConID = args.get_item().findElement("lblConConID");
                    if (args.get_dataItem()["con_con_id"] != null) {
                        lblConConID.innerHTML = args.get_dataItem()["con_con_id"];
                    }
                    else {
                        lblConConID.innerHTML = "";
                    }
                    args.get_item().findElement("lblreploccodeVal").innerHTML = args.get_dataItem()["rep_loc_code"];
                    args.get_item().findElement("lblInfoVal").innerHTML = args.get_dataItem()["info"];
                    args.get_item().findElement("lblPtyNameVal").innerHTML = args.get_dataItem()["pty_name"];
                    args.get_item().findElement("lblinftypcodeVal").innerHTML = args.get_dataItem()["inf_typ_code"];
                    args.get_item().findElement("lblContypcodeVal").innerHTML = args.get_dataItem()["con_typ_code"];
                    args.get_item().findElement("lblNameVal").innerHTML = args.get_dataItem()["name"];
                    args.get_item().findElement("lbldescVal").innerHTML = args.get_dataItem()["description"];
                    args.get_item().findElement("lblreportIDVal").innerHTML = args.get_dataItem()["report_id"];
                    args.get_item().findElement("lblAllowPdfVal").innerHTML = args.get_dataItem()["allow_pdf_flag"];
                    args.get_item().findElement("lblAllowExcelVal").innerHTML = args.get_dataItem()["allow_excel_flag"];
                    args.get_item().findElement("lbldesttype").innerHTML = args.get_dataItem()["rep_des_code"];
                    args.get_item().findElement("lbldesttypeVal").innerHTML = args.get_dataItem()["des_id"];
                    args.get_item().findElement("lbloutputtype").innerHTML = args.get_dataItem()["fmt_code"];
                    args.get_item().findElement("lbloutputtypeVal").innerHTML = args.get_dataItem()["fmt_id"];
                    args.get_item().findElement("lblRunFreqVal").innerHTML = args.get_dataItem()["sch_rpt_frq_id"];
                    args.get_item().findElement("lblEffDate").innerHTML = args.get_dataItem()["effective_date"];
                    var lblTermDate = args.get_item().findElement("lblTermDate");
                    if (args.get_item().get_dataItem().termination_date != null) {
                        lblTermDate.innerHTML = args.get_dataItem()["termination_date"];
                    }
                    else {
                        lblTermDate.innerHTML = "";
                    }
                    var cbsenderflag = args.get_item().findElement("cbsenderflag");
                    if (cbsenderflag != null) {
                        if (args.get_dataItem()["cc_sender_flag"] == true) {
                            cbsenderflag.checked = true;
                        }
                        else {
                            cbsenderflag.checked = false;
                        }
                    }
                    var lblsend_on_date = args.get_item().findElement("lblsend_on_date");
                    if (args.get_dataItem()["send_on_date"] != null) {
                        lblsend_on_date.innerHTML = args.get_dataItem()["send_on_date"];
                    }
                    else {
                        lblsend_on_date.innerHTML = "";
                    }
                    var lblRunFreq = args.get_item().findElement("lblRunFreq");
                    if (args.get_dataItem()["Repfreq"] != null) {
                        lblRunFreq.innerHTML = args.get_dataItem()["Repfreq"];
                    }
                    else {
                        lblRunFreq.innerHTML = "";
                    }
                    var lblReportCode = args.get_item().findElement("lblReportCode");
                    if (args.get_dataItem()["report_code"] != null) {
                        lblReportCode.innerHTML = args.get_dataItem()["report_code"];
                    }
                    else {
                        lblReportCode.innerHTML = "";
                    }
                    var lblSentBy = args.get_item().findElement("lblSentBy");
                    if (args.get_dataItem()["sent_by"] != null) {
                        lblSentBy.innerHTML = args.get_dataItem()["sent_by"];
                    }
                    else {
                        lblSentBy.innerHTML = "";
                    }
                    var lnkEmailSubj = args.get_item().findElement("lnkEmailSubj");
                    if (args.get_item().get_dataItem().email_subject != null) {
                        if (args.get_item().get_dataItem().email_subject.length > 25) {
                            if (lnkEmailSubj != null) {
                                args.get_item().findElement("lnkEmailSubj").innerHTML = args.get_dataItem()["email_subject"];
                                args.get_item().findElement("lnkEmailSubj").style.cursor = "";
                                args.get_item().findElement("lnkEmailSubj").style.textDecoration = "underline";
                                args.get_item().findElement("lnkEmailSubj").style.color = "blue";
                            }
                        }
                        else {
                            args.get_item().findElement("lnkEmailSubj").innerHTML = args.get_dataItem()["email_subject"];
                            args.get_item().findElement("lnkEmailSubj").style.cursor = "default";
                            args.get_item().findElement("lnkEmailSubj").style.textDecoration = "none";
                            args.get_item().findElement("lnkEmailSubj").style.color = "black";

                        }
                    }
                    else {
                        args.get_item().findElement("lnkEmailSubj").innerHTML = "";
                    }
                    if (args.get_item().findElement("DeleteCommandColumn") != null) {
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("sch_rep_id", args.get_dataItem()["sch_rep_id"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("onclick", "javascript:return DeleteSchedule(this)");
                    }
                }

                function DeleteSchedule(sender) {
                    var sch_rep_id = sender.getAttribute("sch_rep_id");
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID%>");
                    if (confirm("Are you sure you want to Delete this Schedule ? ")) {
                        if (rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == false || rgSetupSchedule.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() >= 0) {
                            BatchScheXML = "";
                            AppendScheduleXML(sch_rep_id, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "DELETE");
                            PageMethods.SaveSetupSch("<user_sche_rpt>" + BatchScheXML + "</user_sche_rpt>", SaveSetupSchSuccess, SaveSetupSchFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function rgSetupSchedule_OnBatchEditOpening(sender, args) {
                    if (document.getElementById("<%= hfSchView.ClientID%>").value != "View") {
                        if (LeftClick == "N" && RightClick == "N") {
                            if (window.event != null) {
                                if (window.event.which != undefined) {
                                    if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                        args.set_cancel(true);
                                }
                                else {
                                    if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                        args.set_cancel(true);
                                }
                            }
                        }
                    }
                }

                function rgSetupSchedule_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "report_code") {
                        var rcbReportName = $telerik.findControl(args.get_cell(), "rcbReportName");
                        if (rcbReportName != null) {
                            rcbReportName.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "bnk_acc_code") {
                        var rcbBnkAccount = $telerik.findControl(args.get_cell(), "rcbBnkAccount");
                        if (rcbBnkAccount != null) {
                            rcbBnkAccount.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "rep_des_code") {
                        var rcbDestType = $telerik.findControl(args.get_cell(), "rcbDestType");
                        if (rcbDestType != null) {
                            rcbDestType.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "fmt_code") {
                        var rcbOutputType = $telerik.findControl(args.get_cell(), "rcbOutputType");
                        if (rcbOutputType != null) {
                            rcbOutputType.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "Repfreq") {
                        var rcbRunFrequency = $telerik.findControl(args.get_cell(), "rcbRunFrequency");
                        if (rcbRunFrequency != null) {
                            rcbRunFrequency.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "rep_by_loc_flg" || args.get_columnUniqueName() == "bill_status_flg" || args.get_columnUniqueName() == "cc_sender_flag") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                    }
                    nextRowFlag = "Y";
                }

                function rgSetupSchedule_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "email_subject") {
                        if (nextRowFlag == "Y") {
                            var masterTableView = $find("<%= rgSetupSchedule.ClientID%>").get_masterTableView();
                            var rep_des_code = $find("<%= rgSetupSchedule.ClientID%>").get_batchEditingManager().getCellValue(masterTableView.getCellByColumnUniqueName(args.get_row().control, "rep_des_code"));
                            var inf_typ_code = $find("<%= rgSetupSchedule.ClientID%>").get_batchEditingManager().getCellValue(masterTableView.getCellByColumnUniqueName(args.get_row().control, "inf_typ_code"));
                            if (inf_typ_code == "") {
                                alert("Please check the Contact Method");
                                RightClick = "Y";
                                setTimeout(function () {
                                    $find("<%= rgSetupSchedule.ClientID%>").get_batchEditingManager().openRowForEdit(args.get_row());
                                }, 110);
                                $get($find("<%= rgSetupSchedule.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                            }
                            else if (rep_des_code != inf_typ_code) {
                                alert("Report Destination type and contact method is mismatched");
                                RightClick = "Y";
                                setTimeout(function () {
                                    $find("<%= rgSetupSchedule.ClientID%>").get_batchEditingManager().openRowForEdit(args.get_row());
                                }, 110);
                                $get($find("<%= rgSetupSchedule.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                            }
                            else {
                                RightClick = "N";
                            }
                        }
                        else {
                            nextRowFlag = "Y";
                        }
                    }
                    return false;
                }

                function rgSetupSchedule_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "con_con_id" || args.get_columnUniqueName() == "rep_by_loc_flg" || args.get_columnUniqueName() == "report_id" ||
                            args.get_columnUniqueName() == "bill_status_flg" || args.get_columnUniqueName() == "bnk_acc_id" || args.get_columnUniqueName() == "des_id" ||
                            args.get_columnUniqueName() == "fmt_id" || args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "termination_date" ||
                            args.get_columnUniqueName() == "sent_by" || args.get_columnUniqueName() == "cc_sender_flag" || args.get_columnUniqueName() == "sch_rpt_frq_id" ||
                            args.get_columnUniqueName() == "send_on_date" || args.get_columnUniqueName() == "email_subject") {
                            var dataItem = args.get_row().control;
                            var sch_rep_id = dataItem.getDataKeyValue("sch_rep_id");
                            var oldgrpnum = dataItem.getDataKeyValue("con_con_id");
                            var oldrepbylocflag = dataItem.getDataKeyValue("rep_by_loc_flg");
                            var oldreportid = dataItem.getDataKeyValue("report_id");
                            var oldbillstatusflag = dataItem.getDataKeyValue("bill_status_flg");
                            var oldbnkaccid = dataItem.getDataKeyValue("bnk_acc_id");
                            var olddesid = dataItem.getDataKeyValue("des_id");
                            var oldfmtid = dataItem.getDataKeyValue("fmt_id");
                            var oldeffdate = "";
                            var oldtermdate = "";
                            var oldsentby = dataItem.getDataKeyValue("sent_by");
                            var oldsenderflag = dataItem.getDataKeyValue("cc_sender_flag");
                            var oldschrptfrqid = dataItem.getDataKeyValue("sch_rpt_frq_id");
                            var oldsendondate = dataItem.getDataKeyValue("send_on_date");
                            var oldemailsubj = dataItem.getDataKeyValue("email_subject");
                            var grpnum, repbylocflag, reportid, billstatusflag, bnkaccid, desid, fmtid, effdate, termdate, sentby, senderflag, schrptfrqid, sendondate, emailsubj;

                            if (dataItem.getDataKeyValue("effective_date") != "")
                                oldeffdate = new Date(dataItem.getDataKeyValue("effective_date")).format("MM-dd-yyyy");
                            if (dataItem.getDataKeyValue("termination_date") != "")
                                oldtermdate = new Date(dataItem.getDataKeyValue("termination_date")).format("MM-dd-yyyy");

                            if (args.get_columnUniqueName() == "con_con_id") {
                                grpnum = args.get_editorValue();
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }
                            if (args.get_columnUniqueName() == "rep_by_loc_flg") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = args.get_editorValue();
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "report_id") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = args.get_editorValue();
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "bill_status_flg") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = args.get_editorValue();
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "bnk_acc_id") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = args.get_editorValue();
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "des_id") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = args.get_editorValue();
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "fmt_id") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = args.get_editorValue();
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "effective_date") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = args.get_editorValue();
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "termination_date") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = args.get_editorValue();
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "sent_by") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = args.get_editorValue().toUpperCase();
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "cc_sender_flag") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = args.get_editorValue();
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "sch_rpt_frq_id") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = args.get_editorValue();
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "send_on_date") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = args.get_editorValue();
                                emailsubj = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "email_subject"));
                            }

                            if (args.get_columnUniqueName() == "email_subject") {
                                grpnum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "con_con_id"));
                                repbylocflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rep_by_loc_flg"));
                                reportid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "report_id"));
                                billstatusflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bill_status_flg"));
                                bnkaccid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bnk_acc_id"));
                                desid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "des_id"));
                                fmtid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fmt_id"));
                                effdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                termdate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                sentby = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sent_by"));
                                senderflag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cc_sender_flag"));
                                schrptfrqid = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sch_rpt_frq_id"));
                                sendondate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "send_on_date"));
                                emailsubj = args.get_editorValue().toUpperCase();
                            }
                            if (bnkaccid == "null")
                                bnkaccid = "";
                            if (termdate == "")
                                termdate = "";
                            if (sendondate == "")
                                sendondate = "";
                            if (senderflag == true)
                                senderflag = "Y";
                            else
                                senderflag = "N";
                            if (repbylocflag == true)
                                repbylocflag = "Y";
                            else
                                repbylocflag = "N";
                            if (billstatusflag == true)
                                billstatusflag = "Y";
                            else
                                billstatusflag = "N";
                            var rlbSchedule = $find("<%= rlbSchedule.ClientID%>");
                            var matchItem = rlbSchedule.findItemByValue(sch_rep_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(grpnum + "|" + repbylocflag + "|" + reportid + "|" + billstatusflag + "|" + bnkaccid + "|" + desid + "|" + fmtid + "|" +
                                    effdate + "|" + termdate + "|" + sentby + "|" + senderflag + "|" + schrptfrqid + "|" + sendondate + "|" + emailsubj);
                                item.set_value(sch_rep_id);
                                rlbSchedule.trackChanges();
                                rlbSchedule.get_items().add(item);
                                rlbSchedule.commitChanges();
                            }
                            else {
                                if (grpnum != oldgrpnum || repbylocflag != oldrepbylocflag || reportid != oldreportid || billstatusflag != oldbillstatusflag || bnkaccid != oldbnkaccid ||
                                    desid != olddesid || fmtid != oldfmtid || effdate != oldeffdate || termdate != oldtermdate || sentby != oldsentby || senderflag != oldsenderflag ||
                                    schrptfrqid != oldschrptfrqid || sendondate != oldsendondate || emailsubj != oldemailsubj) {
                                    matchItem.set_text(grpnum + "|" + repbylocflag + "|" + reportid + "|" + billstatusflag + "|" + bnkaccid + "|" + desid + "|" + fmtid + "|" +
                                        effdate + "|" + termdate + "|" + sentby + "|" + senderflag + "|" + schrptfrqid + "|" + sendondate + "|" + emailsubj);

                                }
                                else {
                                    rlbSchedule.trackChanges();
                                    rlbSchedule.get_items().remove(matchItem);
                                    rlbSchedule.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgSchStatus_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        BindScheduleStatus();
                    }
                }

                function rgSchStatus_OnRowDataBound(sender, args) {
                    var ViewSch = document.createElement("input");
                    ViewSch.src = "../Picture/ClaimEntry.png";
                    ViewSch.type = "image";
                    ViewSch.style.height = '12px';
                    ViewSch.style.width = '15px';
                    ViewSch.title = "View Schedule";
                    ViewSch.setAttribute("onclick", "imgViewSch_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("ViewSch").children.length >= 1) {
                        args.get_item().get_cell("ViewSch").removeChild(args.get_item().get_cell("ViewSch").childNodes[1]);
                    }
                    args.get_item().get_cell("ViewSch").appendChild(ViewSch);
                }

                function rgSchStatus_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = decidedHt * 0.30;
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

                function imgViewSch_OnClientClick(sender, args) {
                    var rgSchStatus = $find("<%= rgSchStatus.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentNode.parentNode.rowIndex;
                    if (rgSchStatus.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgSchStatus.get_dataItems().length > 0) {
                            rgSchStatus.selectItem(rowindex - 1);
                        }
                    }

                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                    var ReportFormat = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("fmt_code");
                    if (ReportFormat == "XLS")
                        ReportFormat = "DELIMITEDDATA"
                    else
                        ReportFormat = "PDF"

                    var GrpNum = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("grp_num");
                    var ReportName = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("report_name");
                    ReportName = ReportName.toLowerCase().trim().replace(".rdf", "");

                    var GrpId = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("grp_id");
                    var RepLocFlg = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("rep_by_loc_flg");
                    if (RepLocFlg == true) {
                        var RepLocId = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("rep_loc_id");
                    }
                    else {
                        var RepLocId = "";
                    }
                    var BankAccId = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("bnk_acc_id");
                    if (BankAccId == null) {
                        BankAccId = "";
                    }

                    var rgSchStatus = $find("<%= rgSchStatus.ClientID %>").get_masterTableView();
                    var SendId = "";
                    if (rgSchStatus.get_selectedItems()[0].getDataKeyValue("Sent_id") != null) {
                        SendId = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Sent_id");
                    }

                    var SentType = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Sent_type");
                    var PeriodFrom = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Period_from");
                    var PeriodTo = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Period_to");

                    var PeriodFromDate = new Date(PeriodFrom).format("dd-MMM-yy");
                    var PeriodToDate = new Date(PeriodTo).format("dd-MMM-yy");

                    var RepByLoc = rgSetupSchedule.get_selectedItems()[0].getDataKeyValue("rep_by_loc_flg");
                    if (RepByLoc == false)
                        RepByLoc = "N";
                    else
                        RepByLoc = "Y";
                    var Sch_txn_id = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Sch_txn_id");
                    var CallingType = rgSchStatus.get_selectedItems()[0].getDataKeyValue("Calling_type");

                    // Bill Summary Report
                    if (SentType == "BILL_GEN") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        PageMethods.GetBillGet(SendId, GetBillGetSuccess, GetBillGetFailure)

                        function GetBillGetSuccess(result) {
                            if (CallingType == "RDF") {
                                parmValue = "+P_BIL_HDR_ID=" + SendId + "+P_MASK_SSN=N";
                                if (result[0] == "SUCCESS") {
                                    if (result[1] == "PORTRAIT") {
                                        wsBackStage.GetReportFileName("employee_census", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        wsBackStage.GetReportFileName("employee_census_landscape", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                                    }
                                }
                                else {
                                    alert(result[0]);
                                }
                            }
                            else if (CallingType == "TRDX") {
                                PageMethods.GetBillPDFFileName(SendId, ReportFormat, Sch_txn_id, GetBillPDFFileNameSuccess, GetBillPDFFileNameFailure);
                                $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                            }
                        }

                        function GetBillGetFailure(result) {
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                            alert(result.get_message());
                        }
                    }

                    // Check Register Report
                    else if (SentType == "CHK_REG") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        parmValue = "+P_CHK_BAT_ID=" + SendId + "+P_MASK_SSN=N+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_bnk_acc_id=" + BankAccId + "+P_bnk_filter=Y";
                        ReportName = "chk_reg"
                        var trdxReportFormat = "PDF";
                        var trdxParamValue = "+P_CHK_BAT_ID=" + SendId + "+P_MASK_SSN=N+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_BNK_ACC_ID=" + BankAccId + "+P_BNK_FILTER=Y";
                        if (ReportFormat == "DELIMITEDDATA") {
                            ReportFormat = "DELIMITEDDATA_ONLY";
                            ReportName = "chk_reg_xls";
                        }
                        if (CallingType == "RDF") {
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            if (ReportFormat == "DELIMITEDDATA_ONLY") {
                                trdxParamValue = trdxParamValue + "+P_FOR_EXCEL=Y+P_DISPLAY_OFF=Y";
                                trdxReportFormat = "xlsx"
                            }
                            else {
                                trdxParamValue = trdxParamValue + "+P_FOR_EXCEL=N";
                            }
                            PageMethods.RunSetupScheduleReport(trdxReportFormat, trdxParamValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Check Register Report
                    else if (SentType == "COMP_CHK_REG") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        paramvalue = "+P_COMP_CHK_BAT_HDR_ID=" + SendId + "+P_MASK_SSN=N";
                        rdfparamValue = paramvalue + "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_bnk_acc_id=" + BankAccId + "+P_bnk_filter=Y";
                        trdxParamValue = paramvalue + "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId;
                        if (CallingType == "RDF") {
                            wsBackStage.GetReportFileName("composite_chk_reg", ReportFormat, rdfparamValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            PageMethods.RunSetupScheduleReport(ReportFormat, trdxParamValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Check Reconciliation Report
                    else if (SentType == "CHK_RECON") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_num=" + GrpNum + "+p_bnk_acc_id=" + BankAccId + "+P_bnk_filter=Y+p_from_date=" + PeriodFrom + "+p_to_date=" + PeriodTo;
                            if (ReportFormat == "DELIMITEDDATA") {
                                ReportFormat = "DELIMITEDDATA_ONLY";
                            }
                            wsBackStage.GetReportFileName("chk_recon", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_NUM=" + GrpNum + "+P_BNK_ACC_ID=" + BankAccId + "+P_BNK_FILTER=Y+P_FROM_DATE=" + PeriodFrom + "+P_TO_DATE=" + PeriodTo;
                            if (ReportFormat == "DELIMITEDDATA") {
                                parmValue = parmValue + "+P_FOR_EXCEL=Y";
                                ReportFormat = "xlsx";
                            }
                            else if (ReportFormat == "PDF") {
                                parmValue = parmValue + "+P_FOR_EXCEL=N";
                            }
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Flex Account Summary Report
                    else if (SentType == "FLEX_ACC") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_batch_flag=Y+p_Start_date=" + PeriodFromDate + "+p_End_date=" + PeriodToDate + "+P_FLX_BEN_ID=+P_PLN_ID=+P_PTY_ID=";
                            wsBackStage.GetReportFileName("flx_acc_sum_rpt", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        } else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_BATCH_FLAG=Y+P_START_DATE=" + PeriodFromDate + "+P_END_DATE=" + PeriodToDate + "+P_FLX_BEN_ID=+P_PLN_ID=+P_PTY_ID=";
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Flex Reduction Summary Report
                    else if (SentType == "FLEX_RED") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_batch_flag=Y+p_Start_date=" + PeriodFromDate + "+p_End_date=" + PeriodToDate;
                            wsBackStage.GetReportFileName("flx_reduction_rpt", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_batch_flag=Y+p_Start_date=" + PeriodFromDate + "+p_End_date=" + PeriodToDate;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Aggregate Summary Report
                    else if (SentType == "AGG_SUMM") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        PageMethods.GetSchReins(GrpId, PeriodFromDate, GetSchReinsSuccess, GetSchReinsFailure)

                        PeriodToDate = new Date(PeriodTo).format("dd-MMM-yyyy");
                        var PeriodToDateTRDX = new Date(PeriodTo).format("MM-dd-yyyy");
                        function GetSchReinsSuccess(result) {
                            if (result[0] == "SUCCESS") {
                                if (CallingType == "RDF") {
                                    parmValue = "+cg$p_p_try_id=" + result[2] + "+cg$p_p_rag_id=" + result[1] + "+cg$p_p_as_of_date=" + PeriodToDate + "+cg$p_p_grp_id=" + GrpId;
                                    wsBackStage.GetReportFileName("agg_summ", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                                }
                                else if (CallingType == "TRDX") {
                                    parmValue = "+P_TRY_ID=" + result[2] + "+P_RAG_ID=" + result[1] + "+P_AS_OF_DATE=" + PeriodToDateTRDX + "+P_GRP_ID=" + GrpId;
                                    PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                                }
                            }
                            else {
                                alert(result[0]);
                            }
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                        }

                        function GetSchReinsFailure(result) {
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                            alert(result.get_message());
                        }
                    }

                    // Specific Summary Report
                    else if (SentType == "SPEC_SUMM") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        PageMethods.GetSchReinsSpec(GrpId, PeriodFromDate, GetSchReinsSuccess, GetSchReinsFailure)
                        function GetSchReinsSuccess(result) {
                            if (result[0] == "SUCCESS") {
                                if (CallingType == "RDF") {
                                    parmValue = "+cg$p_p_try_id=" + result[2] + "+cg$p_p_rag_id=" + result[1] + "+cg$p_p_spec_percent=100+cg$p_p_grp_id=" + GrpId;
                                    wsBackStage.GetReportFileName("spec_summ", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                                }
                                else if (CallingType == "TRDX") {
                                    parmValue = "+P_TRY_ID=" + result[2] + "+P_RAG_ID=" + result[1] + "+P_SPEC_PERCENT=100+P_GRP_ID=" + GrpId;
                                    PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                                }
                            }
                            else {
                                alert(result[0]);
                            }
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                        }

                        function GetSchReinsFailure(result) {
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                            alert(result.get_message());
                        }
                    }

                    // Cobra Notifications Report 
                    else if (SentType == "CBR_NOTIFY") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_mask_ssn=Y+p_from_dt=" + PeriodFrom + "+p_to_dt=" + PeriodTo;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_mask_ssn=Y+p_from_dt=" + PeriodFrom + "+p_to_dt=" + PeriodTo;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Cobra Qualifications and Cobra Termination Report 
                    else if ((SentType == "CBR_QUALIFY") || (SentType == "CBR_TERM")) {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        //P_MASK_SSN is removed because SSN is masked in query
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_from_date=" + PeriodFromDate + "+p_to_date=" + PeriodToDate;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            if (SentType == "CBR_TERM")
                                parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_FROM_DATE=" + PeriodFromDate + "+P_TO_DATE=" + PeriodToDate + "+P_FOR_EXCEL=N";
                            else
                                parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_FROM_DATE=" + PeriodFromDate + "+P_TO_DATE=" + PeriodToDate;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Cobra Participants Report
                    else if (SentType == "CBR_ENROLL") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        //P_MASK_SSN is removed for Member ID change
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_from_date=" + PeriodFromDate + "+p_to_date=" + PeriodToDate;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_FROM_DATE=" + PeriodFromDate + "+P_TO_DATE=" + PeriodToDate;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Cobra payment report
                    else if (SentType == "CBR_PYM_BRK") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+P_FROM_DATE=" + PeriodFrom + "+P_END_DATE=" + PeriodTo;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_FROM_DATE=" + PeriodFrom + "+P_END_DATE=" + PeriodTo;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Flex Quartly Report
                    else if (SentType == "FLEX_QTLY_SUMM") {
                        PeriodToDate = new Date(PeriodTo).format("dd-MMM-yyyy");
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_mask_ssn=Y+P_END_DATE=" + PeriodToDate;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_MASK_SSN=Y+P_END_DATE=" + PeriodToDate;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // CBR_DISBURSEMENT_DTL Report
                    else if (SentType == "CBR_DISBURSEMENT_DTL") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+P_RCV_START_DATE=" + PeriodFrom + "+P_RCV_END_DATE=" + PeriodTo;
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_RCV_START_DATE=" + PeriodFrom + "+P_RCV_END_DATE=" + PeriodTo;
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    // Check EOB Report
                    else if (SentType == "CHK_EOB") {
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+P_CHK_BAT_ID=" + SendId + "+p_grp_id=" + GrpId + "+p_mask_ssn=Y";
                            wsBackStage.GetReportFileName("eob_med", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            parmValue = "+P_CHK_BAT_ID=" + SendId + "+P_GRP_ID=" + GrpId + "+P_MASK_SSN=Y";
                            PageMethods.RunSetupScheduleReport(ReportFormat, parmValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }

                    //REINS_HEADCOUNT
                    else if (SentType == "REINS_HEADCOUNT") {
                        var p_rag_id = "";
                        var p_rrp_id = "";
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        PageMethods.GetSchReinsHeadcount(Sch_txn_id, GetSchReinsHeadcountSuccess, GetSchReinsHeadcountFailure)
                        function GetSchReinsHeadcountSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] != undefined) {
                                    p_rag_id = result.split("|")[1];
                                }
                                if (result.split("|")[2] != undefined) {
                                    p_rrp_id = result.split("|")[2];
                                }
                                if (CallingType == "RDF") {
                                    parmValue = "+cg$p_P_GRP_ID=" + GrpId + "+P_SUMMARY_ONLY=" + RepByLoc + "+cg$p_P_RAG_ID=" + p_rag_id + "+cg$p_P_RRP_ID=" + p_rrp_id;
                                    wsBackStage.GetReportFileName("reins_headcount_rpt", ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    trdxParamValue = "+P_SUMMARY_ONLY=" + RepByLoc + "+P_RAG_ID=" + p_rag_id + "+P_RRP_ID=" + p_rrp_id;
                                    PageMethods.RunSetupScheduleReport(ReportFormat, trdxParamValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                                }
                            }
                            else {
                                alert(result.split("|")[1]);
                                $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                            }
                        }
                        function GetSchReinsHeadcountFailure(result) {
                            alert(result.get_message());
                            $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                        }
                    }
                    //CLAIM_DETAIL_BY_EMP
                    else if (SentType == "CLAIM_DETAIL_BY_EMP") {
                        PeriodFromDate = new Date(PeriodFrom).format("MM-dd-yyyy");
                        PeriodToDate = new Date(PeriodTo).format("MM-dd-yyyy");
                        $find("<%= ralpSetupSchedule.ClientID%>").show("<%= tblSetupSchedule.ClientID%>");
                        if (CallingType == "RDF") {
                            parmValue = "+p_grp_id=" + GrpId + "+p_rep_loc_id=" + RepLocId + "+p_paid_date_from=" + PeriodFromDate + "+p_paid_date_to=" + PeriodToDate + "+p_mask_ssn=Y";
                            wsBackStage.GetReportFileName(ReportName, ReportFormat, parmValue, RunReportSuccess, RunReportFailure);
                        }
                        else if (CallingType == "TRDX") {
                            trdxParamValue = "+P_GRP_ID=" + GrpId + "+P_REP_LOC_ID=" + RepLocId + "+P_PAID_DATE_FROM=" + PeriodFromDate + "+P_PAID_DATE_TO=" + PeriodToDate + "+P_MASK_SSN=Y" + "+P_FOR_EXCEL=N";
                            PageMethods.RunSetupScheduleReport(ReportFormat, trdxParamValue, Sch_txn_id, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbFile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpSetupSchedule.ClientID%>").hide("<%= tblSetupSchedule.ClientID%>");
                    alert(retval.get_message());
                }

                function GetBillPDFFileNameSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find('<%= ralpSetupSchedule.ClientID %>').hide('<%= tblSetupSchedule.ClientID %>');
                        alert(result.split("|")[1]);
                        return false;
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "FILE_NAME") {
                            $find('<%= ralpSetupSchedule.ClientID %>').hide('<%= tblSetupSchedule.ClientID %>');
                            document.getElementById("<%= hfParam.ClientID%>").value = result.split("|")[2];
                            $find("<%= rbBillPDFFile.ClientID %>").click();
                        }
                        else if (result.split("|")[1] == "FILE_FORMAT") {
                            PageMethods.GetBillDetRepLocId(result.split("|")[3], result.split("|")[4], result.split("|")[5], function GetBillDetRepLocSuccess(result) {
                                var rep_add_id = result.split("^")[0];
                                var trdxParmValue = ""
                                for (var i = 0; i < rep_add_id.split("|").length; i++) {
                                    if (result.split("^")[1] == "") {
                                        if (trdxParmValue == "") {
                                            trdxParmValue = "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                                        }
                                        else {
                                            trdxParmValue = trdxParmValue + "^" + "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                                        }
                                    }
                                    else {
                                        if (trdxParmValue == "") {
                                            trdxParmValue = "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1] + "|BillingStatementDetails";
                                        }
                                        else {
                                            trdxParmValue = trdxParmValue + "^" + "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1] + "|BillingStatementDetails";
                                        }
                                    }                                    
                                }
                                PageMethods.RunSetupScheduleReport(result.split("^")[3], trdxParmValue, result.split("^")[4], RunReportSuccess, RunReportFailure);
                            });
                        }                        
                    }
                }

                function GetBillPDFFileNameFailure(result) {
                    $find("<%=ralpSetupSchedule.ClientID %>").hide("<%=tblSetupSchedule.ClientID %>");
                    alert(result.get_message());
                }

                function tblSetupSchedule_onkeydown(sender, e) {
                    if (e.keyCode == 119) {
                        rbGetRecord_OnClientClicking('Show Alert', '');
                        return false;
                    }
                }

                // For F4 option
                function rgSetupSchedule_onkeydown(sender, eve) {
                    if (document.getElementById("<%= hfSchView.ClientID%>").value != "View") {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            eve.preventDefault();
                            var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                            if (masterTableView.get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            PopulateCopyRecord();
                        }
                    }
                }

                function PopulateCopyRecord() {
                    var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                    var selectedItem = masterTableView.get_selectedItems()[0];
                    if (!$find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() && !$find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().hasChanges(masterTableView) == true) {
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_text(selectedItem.getDataKeyValue("grp_num"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_value(selectedItem.getDataKeyValue("con_con_id"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbRepLoc").set_value(selectedItem.getDataKeyValue("rep_loc_code"));
                        document.getElementById("<%= cbRepLoc.ClientID %>").checked = selectedItem.getDataKeyValue("rep_by_loc_flg");
                        document.getElementById("<%= cbSendNew.ClientID %>").checked = selectedItem.getDataKeyValue("bill_status_flg");
                        document.getElementById("<%= cbsendCC.ClientID %>").checked = selectedItem.getDataKeyValue("cc_sender_flag");
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").set_text(selectedItem.getDataKeyValue("report_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRprtName").set_value(selectedItem.getDataKeyValue("report_id"));
                        if (masterTableView.getCellByColumnUniqueName(selectedItem, "bnk_acc_code").children[0].children[0].innerText.trim() != "") {
                            $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").set_text(selectedItem.getDataKeyValue("bnk_acc_code"));
                            $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").set_value(selectedItem.getDataKeyValue("bnk_acc_id"));
                        }
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactinfo").set_value(selectedItem.getDataKeyValue("info"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReceipientName").set_value(selectedItem.getDataKeyValue("pty_name"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").set_text(selectedItem.getDataKeyValue("rep_des_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbDestiType").set_value(selectedItem.getDataKeyValue("des_id"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").set_text(selectedItem.getDataKeyValue("fmt_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbOutput").set_value(selectedItem.getDataKeyValue("fmt_id"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").set_value(selectedItem.getDataKeyValue("con_typ_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").set_value(selectedItem.getDataKeyValue("inf_typ_code"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpEffectiveDate").set_selectedDate(new Date(selectedItem.getDataKeyValue("effective_date")));
                        if (masterTableView.getCellByColumnUniqueName(selectedItem, "termination_date").children[0].innerText.trim() == "") {
                            $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpTerminationDate").set_selectedDate("");
                        }
                        else {
                            $find("<%= rwScheduleSave.ClientID %>" + "_C_rdpTerminationDate").set_selectedDate(new Date(selectedItem.getDataKeyValue("termination_date")));
                        }
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbSentByWin").set_value(selectedItem.getDataKeyValue("sent_by"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").set_text(selectedItem.getDataKeyValue("Repfreq"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbRunFreq").set_value(selectedItem.getDataKeyValue("sch_rpt_frq_id"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rntbSendOnDate").set_value(selectedItem.getDataKeyValue("send_on_date"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbEmailSub").set_value(selectedItem.getDataKeyValue("email_subject"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbGroup").set_value(selectedItem.getDataKeyValue("name"));
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReportingLocation").set_value(selectedItem.getDataKeyValue("description"));
                        $find("<%= rwScheduleSave.ClientID %>").set_title("Add Schedule");
                        $find("<%= rwScheduleSave.ClientID %>").show();
                        $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").get_inputDomElement().focus();
                    }
                    else if ($find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().hasChanges(masterTableView) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                // For F3 option     

                function GetAddedRecordCount() {
                    var count = 0;
                    var totItemCount = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                        if ($find("<%= rgSetupSchedule.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                            count++;
                        else
                            break;
                    }
                    return count;
                }

                function rcbReportName_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var selectedItem = masterTableView.get_selectedItems()[0];
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            sender.control.set_text($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "report_code").children[0].children[0].innerHTML.trim());
                            sender.control.set_value($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "report_id").children[0].children[0].innerHTML.trim());
                            document.getElementById(sender.id.replace("report_code_rcbReportName", "report_id_hfreportid")).value = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "report_id").children[0].children[0].innerHTML.trim();
                            document.getElementById(sender.id.replace("report_code_rcbReportName", "allow_pdf_flag_hfAllowPdf")).value = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "allow_pdf_flag").children[0].children[0].innerHTML.trim();
                            document.getElementById(sender.id.replace("report_code_rcbReportName", "allow_excel_flag_hfAllowExcel")).value = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "allow_excel_flag").children[0].children[0].innerHTML.trim();
                            var rcbRepfreq = $find(sender.id.replace("report_code_rcbReportName", "Repfreq_rcbRunFrequency"));
                            rcbRepfreq.clearSelection();
                            rcbRepfreq.clearItems();
                            var rcbOutputType = $find(sender.id.replace("report_code_rcbReportName", "fmt_code_rcbOutputType"));
                            rcbOutputType.clearSelection();
                            rcbOutputType.clearItems();
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rcbBnkAccount_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            bnk_acc_id = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "bnk_acc_id").children[0].children[0].innerHTML.trim();
                            if (bnk_acc_id != "") {
                                sender.control.set_text($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "bnk_acc_code").children[0].children[0].innerHTML.trim());
                                sender.control.set_value(bnk_acc_id);
                                document.getElementById(sender.id.replace("bnk_acc_code_rcbBnkAccount", "bnk_acc_id_hfbnkaccid")).value = bnk_acc_id;
                            }
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rcbDestType_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            sender.control.set_text($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "rep_des_code").children[0].children[0].innerHTML.trim());
                            sender.control.set_value($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "des_id").children[0].children[0].innerHTML.trim());
                            document.getElementById(sender.id.replace("rep_des_code_rcbDestType", "des_id_hfdesid")).value = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "des_id").children[0].children[0].innerHTML.trim();
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rcbOutputType_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            sender.control.set_text($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "fmt_code").children[0].children[0].innerHTML.trim());
                            sender.control.set_value($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "fmt_id").children[0].children[0].innerHTML.trim());
                            document.getElementById(sender.id.replace("fmt_code_rcbOutputType", "fmt_id_hffmtid")).value = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "fmt_id").children[0].children[0].innerHTML.trim();
                            sender.control.hideDropDown();
                        }
                        eve.preventDefault();
                    }
                }

                function rtbSentBy_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var sentBy = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "sent_by").children[0].children[0].innerHTML.trim();
                            sender.control.set_value(sentBy);
                        }
                        eve.preventDefault();
                    }
                }

                function diEffDateDate_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var EffdatePrevRow = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Eff_Date = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(EffdatePrevRow, "effective_date").children[0].children[0].innerHTML.trim();
                            $find(sender.id).set_value(Eff_Date);
                        }
                        eve.preventDefault();
                    }
                }

                function diTermDateDate_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var TermdatePrevRow = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            Term_Date = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(TermdatePrevRow, "termination_date").children[0].children[0].innerHTML.trim();
                            if (Term_Date == "")
                                sender.control.set_value("");
                            else
                                sender.control.set_selectedDate(new Date(Term_Date));
                        }
                        eve.preventDefault();
                    }
                }

                function rtbSendOnDate_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            send_on_date = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "send_on_date").children[0].children[0].innerHTML.trim();
                            if (send_on_date == "null")
                                sender.control.set_value("");
                            else
                                sender.control.set_value(send_on_date);
                        }
                        eve.preventDefault();
                    }
                }

                var rowIndexval;
                function rcbRunFrequency_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            var rowIndexID = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                            rowIndexval = rowIndex;
                            reportnameid = document.getElementById(sender.id.replace("Repfreq_rcbRunFrequency", "report_id_hfreportid")).value;
                            freq = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "Repfreq").children[0].children[0].innerHTML.trim();
                            if (reportnameid != undefined) {
                                sender.control.hideDropDown();
                                PageMethods.GetCountfrq(reportnameid, freq, GetCountfrqSuccess, GetCountfrqFailure);
                            }
                            else {
                                sender.control.set_text("");
                            }
                        }
                        eve.preventDefault();
                    }
                }

                function GetCountfrqSuccess(count) {
                    if (parseInt(count[1]) > 0) {
                        var masterTableView = $find("<%= rgSetupSchedule.ClientID %>").get_masterTableView();
                        var schrptfrqID;
                        if ($find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1] < 0) {
                            var selectedItem = masterTableView.get_selectedItems()[0];
                            schrptfrqID = masterTableView.getCellByColumnUniqueName(selectedItem, "sch_rpt_frq_id").children[0].children[0].innerHTML.trim();
                            $telerik.findControl(document, "rcbRunFrequency").set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "Repfreq").children[0].children[0].innerHTML.trim());
                            $telerik.findControl(document, "rcbRunFrequency").set_value(schrptfrqID);
                            document.getElementById($telerik.findControl(document, "rcbRunFrequency").get_id().replace("Repfreq_rcbRunFrequency", "sch_rpt_frq_id_hfschrptfrqid")).value = schrptfrqID;
                            $telerik.findControl(document, "rcbRunFrequency").hideDropDown();
                        }
                        else {
                            schrptfrqID = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndexval, "sch_rpt_frq_id").children[0].children[0].innerHTML.trim();
                            $telerik.findControl(document, "rcbRunFrequency").set_text($find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndexval, "Repfreq").children[0].children[0].innerHTML.trim());
                            $telerik.findControl(document, "rcbRunFrequency").set_value(schrptfrqID);
                            document.getElementById($telerik.findControl(document, "rcbRunFrequency").get_id().replace("Repfreq_rcbRunFrequency", "sch_rpt_frq_id_hfschrptfrqid")).value = schrptfrqID;
                            $telerik.findControl(document, "rcbRunFrequency").hideDropDown();
                        }
                    }
                    else {
                        $telerik.findControl(document, "rcbRunFrequency").set_text("");
                        $telerik.findControl(document, "rcbRunFrequency").requestItems();
                        $telerik.findControl(document, "rcbRunFrequency").showDropDown();
                    }
                }

                function GetCountfrqFailure(result) {
                    alert(result[0].get_message());
                }

                function rtbEmailSub_onkeydown(sender, eve) {
                    var currentRecIndex = $find("<%= rgSetupSchedule.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (currentRecIndex == 0) {
                            alert("No record to copy value from.");
                        }
                        else {
                            var rowIndex = $find("rgSetupSchedule").get_masterTableView().get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                            email_subject = $find("rgSetupSchedule").get_masterTableView().getCellByColumnUniqueName(rowIndex, "email_subject").children[0].innerText.trim();
                            if (email_subject == "")
                                sender.control.set_value("");
                            else
                                sender.control.set_value(email_subject);
                        }
                        eve.preventDefault();
                    }
                }

                //Added by Balkis on 29-Dec-2016 - Begin
                function rcbGroupfilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbGroupfilter", "rcbBankAccFilter")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupfilter", "rcbBankAccFilter")).clearItems();
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbGroupfilter_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbGroupfilter", "rcbBankAccFilter")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupfilter", "rcbBankAccFilter")).clearItems();
                    }
                }

                function rcbBankAccFilter_OnClientItemsRequesting(sender, args) {
                    var GrpNum = "";
                    var rcbGroupfilter = $find(sender.get_id().replace("rcbBankAccFilter", "rcbGroupfilter"));

                    if (rcbGroupfilter.get_value() != "") {
                        GrpNum = rcbGroupfilter.get_text();
                    }
                    args.get_context()["GrpNum"] = GrpNum;
                }

                function rcbReportNamefilter_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbRunFrequencyfilter")).clearSelection();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbRunFrequencyfilter")).clearItems();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbOutputTypefilter")).clearSelection();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbOutputTypefilter")).clearItems();
                    }
                }


                function rcbReportNamefilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbRunFrequencyfilter")).clearSelection();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbRunFrequencyfilter")).clearItems();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbOutputTypefilter")).clearSelection();
                        $find(sender.get_id().replace("rcbReportNamefilter", "rcbOutputTypefilter")).clearItems();
                        document.getElementById("<%= hfPdfFlag.ClientID%>").value = "";
                        document.getElementById("<%= hfExcelFlag.ClientID%>").value = "";
                        sender.clearSelection();
                        sender.clearItems();
                    }
                    else {
                        document.getElementById("<%= hfPdfFlag.ClientID%>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_pdf_flag");
                        document.getElementById("<%= hfExcelFlag.ClientID%>").value = sender.get_selectedItem().get_attributes().getAttribute("allow_excel_flag");
                    }
                }

                function rcbRunFrequencyfilter_OnClientItemsRequesting(sender, args) {
                    var rcbReportNamefilter = $find(sender.get_id().replace("rcbRunFrequencyfilter", "rcbReportNamefilter"));

                    if (rcbReportNamefilter.get_value() != "") {
                        args.get_context()["report_id"] = rcbReportNamefilter.get_value();
                    }
                    else {
                        args.get_context()["report_id"] = "";
                    }
                }
                //Added by Balkis on 29-Dec-2016 - End

                function rcbGroupfilter_OnClientDropDownOpening(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbDestTypefilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbOutputTypefilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbBankAccFilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function rcbRunFrequencyfilter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                    }
                }

                function lnkEmailSubj_OnClientClick(sender) {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID %>");
                    var GridRowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    if (sender.innerHTML.length > 25) {
                        document.getElementById("rwEmailSubj_C_lblEmailSubj").innerHTML = sender.innerHTML.toUpperCase();
                        $find("<%= rwEmailSubj.ClientID %>").show();
                        $find("<%= rwEmailSubj.ClientID %>").set_height(document.getElementById("<%= tblEmailSubj.ClientID %>").clientHeight + 50);
                        $find("<%= rwEmailSubj.ClientID %>").set_width(document.getElementById("<%= tblEmailSubj.ClientID %>").clientWidth + 20);
                    }
                    return false;
                }

                document.oncontextmenu = function () {
                    return false;
                }

                function SaveChanges_OnClientClick(sender, args) {
                    $find("<%= ralpSetupSchedule.ClientID %>").show("<%= tblSetupSchedule.ClientID %>");
                    BatchScheXML = "";
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID%>");
                    var masterTableView = $find("<%= rgSetupSchedule.ClientID%>").get_masterTableView();
                    var result;
                    var GridHasChanges = rgSetupSchedule.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        result = FormScheduleXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.SaveSetupSch("<user_sche_rpt>" + BatchScheXML + "</user_sche_rpt>", SaveSetupSchSuccess, SaveSetupSchFailure);

                    }
                    else {
                        if (masterTableView.get_dataItems().length > 0) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                                return false;
                            }
                        }
                        alert("No changes to save");
                        $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                    }
                    return false;
                }

                function SaveSetupSchSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[1]);
                        $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                    }
                    else {
                        ClearBatchEditChanges($find("<%= rgSetupSchedule.ClientID%>"));
                        $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                        BindSetupSchedule();
                    }
                }

                function SaveSetupSchFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= tblSetupSchedule.ClientID %>");
                }

                function FormScheduleXML() {
                    BatchScheXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    // Update Items
                    var rlbSchedule = $find("<%= rlbSchedule.ClientId %>");
                    var listBoxItemCount = rlbSchedule.get_items().get_count();
                    var listItemIndex, item;
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        item = rlbSchedule.getItem(listItemIndex);
                        AppendScheduleXML(item.get_value(), item.get_text().split("|")[7], item.get_text().split("|")[8], item.get_text().split("|")[9], item.get_text().split("|")[12].replace(/,/g, ''),
                            item.get_text().split("|")[2], item.get_text().split("|")[6], item.get_text().split("|")[0], item.get_text().split("|")[5], "",
                            item.get_text().split("|")[13].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), item.get_text().split("|")[4],
                            item.get_text().split("|")[11], item.get_text().split("|")[10], item.get_text().split("|")[1], item.get_text().split("|")[3], 'UPDATE');
                    }
                }

                function AppendScheduleXML(schrepid, effdate, termdate, sentby, sendondate, reportid, fmtid, conconid, desid, coninfid, emailsubj, bnkaccid, schrptfrqid, senderflag, repbylocflag, billstatusflag, mode) {
                    if (navigator.userAgent.indexOf("Firefox") == 61) {
                        if (effdate != "")
                            effdate = new Date(effdate.replace(/-/g, ' ')).format("dd-MMM-yyyy");
                        if (termdate != "")
                            termdate = new Date(termdate.replace(/-/g, ' ')).format("dd-MMM-yyyy");
                    }
                    else {
                        if (effdate != "")
                            effdate = new Date(effdate).format("dd-MMM-yyyy");
                        if (termdate != "")
                            termdate = new Date(termdate).format("dd-MMM-yyyy");
                    }

                    BatchScheXML = BatchScheXML + "<scheduled_rpt>";
                    BatchScheXML = BatchScheXML + "<sch_rep_id>" + schrepid + "</sch_rep_id>";
                    BatchScheXML = BatchScheXML + "<effective_date>" + effdate + "</effective_date>";
                    BatchScheXML = BatchScheXML + "<termination_date>" + termdate + "</termination_date>";
                    BatchScheXML = BatchScheXML + "<sent_by>" + sentby + "</sent_by>";
                    BatchScheXML = BatchScheXML + "<send_on_date>" + sendondate + "</send_on_date>";
                    BatchScheXML = BatchScheXML + "<report_id>" + reportid + "</report_id>";
                    BatchScheXML = BatchScheXML + "<fmt_id>" + fmtid + "</fmt_id>";
                    BatchScheXML = BatchScheXML + "<con_con_id>" + conconid + "</con_con_id>";
                    BatchScheXML = BatchScheXML + "<des_id>" + desid + "</des_id>";
                    BatchScheXML = BatchScheXML + "<con_inf_id>" + coninfid + "</con_inf_id>";
                    BatchScheXML = BatchScheXML + "<email_subject>" + emailsubj + "</email_subject>";
                    BatchScheXML = BatchScheXML + "<bnk_acc_id>" + bnkaccid + "</bnk_acc_id>";
                    BatchScheXML = BatchScheXML + "<sch_rpt_frq_id>" + schrptfrqid + "</sch_rpt_frq_id>";
                    BatchScheXML = BatchScheXML + "<cc_sender_flag>" + senderflag + "</cc_sender_flag>";
                    BatchScheXML = BatchScheXML + "<rep_by_loc_flg>" + repbylocflag + "</rep_by_loc_flg>";
                    BatchScheXML = BatchScheXML + "<bill_status_flg>" + billstatusflag + "</bill_status_flg>";
                    BatchScheXML = BatchScheXML + "<mode>" + mode + "</mode>";
                    BatchScheXML = BatchScheXML + "</scheduled_rpt>";
                }

                function ClearBatchEditChanges(sender) {
                    $find("<%= rlbSchedule.ClientId %>").get_items().clear();
                    BatchScheXML = "";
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
                            else
                                break;
                        }
                    }
                }

                function CancelChanges_OnClientClick(sender, args) {
                    var rgSetupSchedule = $find("<%= rgSetupSchedule.ClientID%>");
                    if (rgSetupSchedule.get_masterTableView().get_dataItems().length == 0) {
                        return false;
                    }
                    else {
                        if (rgSetupSchedule.get_batchEditingManager().hasChanges(rgSetupSchedule.get_masterTableView()) == true || rgSetupSchedule.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                return false;
                            }
                        }
                    }
                    nextRowFlag = "N";
                    ClearBatchEditChanges(rgSetupSchedule);
                    DeleteNegativeIndexItem(rgSetupSchedule);
                    if (rgSetupSchedule.get_masterTableView().get_dataItems().length != 0) {
                        BindSetupSchedule();
                    }
                    return false;
                }

                function imgbtnFind_OnClientClick(sender) {
                    $find("<%= rwGroups.ClientID %>").show();
                    var rgFindGroup = $find("<%= rgFindGroup.clientID%>");
                    var filterRow = $telerik.$(rgFindGroup.get_element()).find(".rgFilterRow");
                    var txtGrpNum = $telerik.findElement(filterRow[0], "grp_num");
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var txtGrpLocation = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var txtGrpName = $telerik.findElement(filterRow[0], "FullName");
                    var txtConTypCode = $telerik.findElement(filterRow[0], "con_typ_code");
                    var txtinfTypCode = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var txteffectivedate = $telerik.findElement(filterRow[0], "effective_date");
                    var txtterminationdate = $telerik.findElement(filterRow[0], "termination_date");
                    var txtInfo = $telerik.findElement(filterRow[0], "info");
                    rgFindGroup.get_masterTableView().get_filterExpressions().clear();
                    txtGrpNum.value = "";
                    txtGrpLocation.value = "";
                    txtGrpName.value = "";
                    txtConTypCode.value = "";
                    txtinfTypCode.value = "";
                    txtInfo.value == "";
                    txtfidssn.value = "";
                    EmptyGrid();
                    $telerik.findElement(filterRow[0], "grp_num").focus();
                    return false;
                }

                function rgFindGroup_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "px";
                        }
                    }
                }

                function rgFindGroup_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgFindGroup = $find("<%= rgFindGroup.clientID%>");
                    var filterRow = $telerik.$(rgFindGroup.get_element()).find(".rgFilterRow");
                    var txtGrpNum = $telerik.findElement(filterRow[0], "grp_num");
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var txtGrpLocation = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var txtGrpName = $telerik.findElement(filterRow[0], "FullName");
                    var txtConTypCode = $telerik.findElement(filterRow[0], "con_typ_code");
                    var txtinfTypCode = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var txtInfo = $telerik.findElement(filterRow[0], "info");
                    var txteffectivedate = $telerik.findElement(filterRow[0], "effective_date");
                    var txtterminationdate = $telerik.findElement(filterRow[0], "termination_date");
                    if (txtGrpNum.value == "" && txtGrpLocation.value == "" && txtGrpName.value == "" && txtConTypCode.value == "" && txtinfTypCode.value == "" && txtInfo.value == "" && txtfidssn.value == "" && txteffectivedate.value == "" && txtterminationdate.value == "")
                        EmptyGrid();
                    else {
                        if (txtGrpNum.value == "") {
                            alert(" Please enter value for Group #");
                            return false;
                        }
                        else {
                            BindGrpGrid();
                        }
                    }
                }

                function EmptyGrid() {
                    var rgFindGroup = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
                    rgFindGroup.clearSelectedItems();
                    rgFindGroup.set_virtualItemCount(0);
                    rgFindGroup.set_dataSource(new Array());
                    rgFindGroup.dataBind();
                    $find("<%= rgFindGroup.ClientID %>").get_element().style.height = "100" + "px";
                    $find("<%= rgFindGroup.ClientID %>").repaint();
                    $find("<%= rwGroups.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
                }

                function BindGrpGrid() {
                    $find("<%= ralpSetupSchedule.ClientID %>").show("<%= rgFindGroup.ClientID %>");
                    var masterTableView = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
                    PageMethods.GetGrpList($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetGrpListSuccess, GetGrpListFailure);
                    return false;
                }
                function GetGrpListSuccess(grpList) {
                    var rgFindGroup = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
                    if (grpList.length > 0) {
                        if (grpList[0].ErrMsg == "SUCCESS") {
                            rgFindGroup.set_virtualItemCount(grpList[0].RowCount);
                            rgFindGroup.set_dataSource(grpList);
                            rgFindGroup.clearSelectedItems();
                            rgFindGroup.dataBind();
                            rgFindGroup_GridCreated($find("<%= rgFindGroup.ClientID%>"), '');
                            if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 85;
                                $find("<%= rgFindGroup.ClientID %>").get_element().style.height = Height + "px";
                                $find("<%= rgFindGroup.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgFindGroup.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgFindGroup.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgFindGroup.ClientID %>").get_element().style.height = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                                $find("<%= rgFindGroup.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(grpList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    $find("<%= rwGroups.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwGroups.ClientID %>").set_width(document.getElementById("<%= rgFindGroup.ClientID %>").clientWidth + 30 + "px");
                    $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= rgFindGroup.ClientID %>");
                }

                function GetGrpListFailure(result) {
                    $find("<%= ralpSetupSchedule.ClientID %>").hide("<%= rgFindGroup.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rgFindGroup_OnRowSelected(sender, args) {
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_text(args.get_item().get_dataItem()["grp_num"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbGroup").set_value(args.get_item().get_dataItem()["con_con_id"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbRepLoc").set_value(args.get_item().get_dataItem()["rep_loc_code"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactinfo").set_value(args.get_item().get_dataItem()["info"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReceipientName").set_value(args.get_item().get_dataItem()["FullName"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactType").set_value(args.get_item().get_dataItem()["con_typ_code"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbContactMethod").set_value(args.get_item().get_dataItem()["inf_typ_code"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbGroup").set_value(args.get_item().get_dataItem()["GrpName"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rtbReportingLocation").set_value(args.get_item().get_dataItem()["RepDesc"]);
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearSelection();
                    $find("<%= rwScheduleSave.ClientID %>" + "_C_rcbBankAcc").clearItems();
                    $find("<%= rwGroups.ClientID %>").close();
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblSetupSchedule" runat="server" width="100%" style="table-layout: fixed"
                onkeydown="return tblSetupSchedule_onkeydown(this, event);">
                <tr>
                    <td>
                        <telerik:RadButton ID="rbGetRecord" runat="server" AutoPostBack="false" ToolTip="Get Schedule"
                            ValidationGroup="VgSetupSchedule" Text="Get Schedule - F8" OnClientClicking="rbGetRecord_OnClientClicking">
                        </telerik:RadButton>
                        <asp:CheckBox ID="cbInactive" runat="server" Text="Show Inactive" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgSetupSchedule" runat="server" Width="100%" AllowSorting="true"
                            ValidationSettings-EnableValidation="true" PagerStyle-AlwaysVisible="true" AllowPaging="true"
                            PageSize="100" AllowFilteringByColumn="true" onkeydown="rgSetupSchedule_onkeydown(this, event);"
                            AllowMultiColumnSorting="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ValidationSettings ValidationGroup="VgSetupSchedule" />
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgSetupSchedule_OnCommand" OnRowSelected="rgSetupSchedule_OnRowSelected"
                                    OnBatchEditCellValueChanged="rgSetupSchedule_OnBatchEditCellValueChanged" OnRowDataBound="rgSetupSchedule_OnRowDataBound"
                                    OnGridCreated="rgSetupSchedule_OnGridCreated" OnBatchEditOpened="rgSetupSchedule_OnBatchEditOpened"
                                    OnRowSelecting="rgSetupSchedule_OnRowSelecting" OnBatchEditOpening="rgSetupSchedule_OnBatchEditOpening"
                                    OnBatchEditClosed="rgSetupSchedule_OnBatchEditClosed" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                BatchEditingSettings-EditType="Row" BatchEditingSettings-OpenEditingEvent="MouseUp"
                                ClientDataKeyNames="sch_rep_id,con_con_id,rep_by_loc_flg,grp_num,fmt_code,fmt_id,report_name,grp_id,rep_loc_id,bnk_acc_id
                                ,bnk_acc_code,rep_loc_code,con_typ_code,inf_typ_code,info,pty_name,name,description,report_code,report_id,rep_des_code
                                ,des_id,sent_by,effective_date,termination_date,send_on_date,Repfreq,sch_rpt_frq_id,email_subject,bill_status_flg,cc_sender_flag
                                ,allow_pdf_flag,allow_excel_flag"
                                AllowMultiColumnSorting="true">
                                <CommandItemTemplate>
                                    <table id="tblSetupSchedule" runat="server" width="100%" style="white-space: nowrap">
                                        <tr>
                                            <td style="width: 20px; white-space: nowrap;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Schedule" OnClientClick="return SetupSch_OnClientClick(this);" />
                                            </td>
                                            <td style="width: 75px; white-space: nowrap">
                                                <asp:LinkButton ID="InitInsertButton" OnClientClick="return SetupSch_OnClientClick(this);"
                                                    runat="server" Text="Add Schedule" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="SaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                    OnClientClick="return SaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                            </td>
                                            <td style="width: 75px; white-space: nowrap">
                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return SaveChanges_OnClientClick(this);"
                                                    ValidationGroup="VgSetupSchedule">
                                                </asp:LinkButton>
                                            </td>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="CancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                    ToolTip="Cancel changes" OnClientClick="return CancelChanges_OnClientClick(this);" />
                                            </td>
                                            <td align="left" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return CancelChanges_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="center">
                                                <asp:Label ID="lblF4" runat="server" Text="Please click on the record & press F4 to copy"
                                                    SkinID="NoBold"></asp:Label>
                                            </td>
                                            <td style="white-space: nowrap;" align="right" width="200px"></td>
                                            <td align="right" width="50px" style="white-space: nowrap">
                                                <asp:LinkButton ID="lbClear" OnClientClick="return lbClear_OnClientClick(this);"
                                                    ToolTip="Clear" runat="server" Text="Clear" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 25px">
                                                <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                    ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="grp_num" DataType="System.String" FilterControlAltText="Filter grp_num column"
                                        AutoPostBackOnFilter="false" HeaderText="Group #" SortExpression="grp_num" UniqueName="grp_num"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbGroupfilter" runat="server" EmptyMessage="" Width="110px"
                                                DropDownWidth="370px" AutoPostBack="false" EnableLoadOnDemand="true" Filter="StartsWith"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientItemsRequesting="rcbGroupFilter_OnClientItemsRequesting"
                                                MarkFirstMatch="true" OnClientDropDownClosed="rcbGroupfilter_OnClientDropDownClosed"
                                                OnClientDropDownOpening="rcbGroupfilter_OnClientDropDownOpening" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientSelectedIndexChanged="rcbGroupfilter_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                <asp:Label ID="lblGroup" runat="server" Text="Group #"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px; min-width: 250px; max-width: 250px;">
                                                                <asp:Label ID="lblLocfilter" runat="server" Text="GroupName"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                             <table>
                                                <tr>
                                                    <td valign="top" align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                        #= Text #
                                                    </td>
                                                    <td valign="top" align="left" style="width: 250px; min-width: 250px; max-width: 250px;">
                                                        #=  Attributes.name #
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="con_con_id" UniqueName="con_con_id" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfconconid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblConConID" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                        HeaderText="Reporting Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblreploccodeVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblreploccode" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="rep_by_loc_flg" HeaderText="Rep Loc?" SortExpression="rep_by_loc_flg"
                                        UniqueName="rep_by_loc_flg" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbrep_by_loc_flg" runat="server" TabIndex="1" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbreplocflag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="report_code" DataType="System.String" FilterControlAltText="Filter report_code column"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo" HeaderText="Report Name"
                                        AutoPostBackOnFilter="false" SortExpression="report_code" UniqueName="report_code">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbReportNamefilter" runat="server" AppendDataBoundItems="true"
                                                Width="155px" OnClientItemsRequesting="rcbReportName_OnClientItemsRequesting"
                                                OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="900px" EnableLoadOnDemand="true"
                                                AutoPostBack="false" Filter="StartsWith" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                OnClientDropDownClosed="rcbReportNamefilter_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbReportNamefilter_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true">
                                                <HeaderTemplate>
                                                    <table width="920px">
                                                        <tr>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lblHdrDescfilter" runat="server" Text="Report Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 210px; min-width: 210px; max-width: 210px;">
                                                                <asp:Label ID="lblRdffilter" runat="server" Text="RDF Name"></asp:Label>
                                                            </td>
                                                            <td style="width: 160px; min-width: 160px; max-width: 160px;">
                                                                <asp:Label ID="lblTrdxNamefilter" runat="server" Text="TRDX Name"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px; min-width: 200px; max-width: 200px;">
                                                                <asp:Label ID="lblFailMailfilter" runat="server" Text="Failure Email To"></asp:Label>
                                                            </td>
                                                            <td style="width: 360px; min-width: 360px; max-width: 360px;">
                                                                <asp:Label ID="lblFailMsgfilter" runat="server" Text="Failure Message"></asp:Label>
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
                                                                    <td valign="top" align="left" style="width: 160px; min-width: 160px; max-width: 160px;">
                                                                       #=  Attributes.trdx_report_name #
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
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportName">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbReportName" runat="server" TabIndex="2" MarkFirstMatch="true"
                                                Width="135px" AutoPostBack="false" OnClientItemsRequesting="rcbReportName_OnClientItemsRequesting"
                                                OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="780px" EnableLoadOnDemand="true"
                                                OnClientDropDownClosed="rcbRptName_OnClientDropDownClosed" onkeydown="return rcbReportName_onkeydown(this, event);"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested">
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportName">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="920px">
                                                        <tr>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lblHdrDesc" runat="server" Text="Report Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 210px; min-width: 210px; max-width: 210px;">
                                                                <asp:Label ID="lblRepName" runat="server" Text="RDF Name"></asp:Label>
                                                            </td>
                                                            <td style="width: 210px; min-width: 210px; max-width: 210px;">
                                                                <asp:Label ID="lblTrdxName" runat="server" Text="TRDX Name"></asp:Label>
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
                                                        <td valign="top" align="left" style="width: 210px; min-width: 210px; max-width: 210px;">
                                                            #=  Attributes.trdx_report_name #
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
                                                ValidationGroup="VgSetupSchedule" InitialValue="" Display="Dynamic" ErrorMessage="Please select Report Name"
                                                ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblReportCode" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="report_id" UniqueName="report_id" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfreportid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblreportIDVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="allow_pdf_flag" UniqueName="allow_pdf_flag" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfAllowPdf" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAllowPdfVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="allow_excel_flag" UniqueName="allow_excel_flag" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfAllowExcel" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAllowExcelVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="bill_status_flg" HeaderText="Send New?" SortExpression="bill_status_flg"
                                        UniqueName="bill_status_flg" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbbill_status_flg" runat="server" TabIndex="3" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbbillflag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="bnk_acc_code" DataType="System.String" FilterControlAltText="Filter bnk_acc_code column"
                                        HeaderText="Bank Account" CurrentFilterFunction="StartsWith" SortExpression="bnk_acc_code"
                                        AutoPostBackOnFilter="false" UniqueName="bnk_acc_code" FilterControlWidth="75%"
                                        AndCurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbBankAccFilter" runat="server" EmptyMessage="" Width="110px"
                                                AutoPostBack="false" Filter="StartsWith" EnableLoadOnDemand="true" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                DropDownWidth="420px" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                OnClientItemsRequesting="rcbBankAccFilter_OnClientItemsRequesting" OnClientDropDownClosed="rcbBankAccFilter_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table width="390px">
                                                        <tr>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrAcc" runat="server" Text="Bank Account"></asp:Label>
                                                            </td>
                                                            <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 180px; min-width: 180px; max-width: 180px;">
                                                                <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                 <table Width="390px">
                                                     <tr>
                                                       <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                           #= Text #
                                                       </td>
                                                       <td valign="top" align="left" style="width: 110px; min-width: 110px; max-width: 110px;">
                                                           #=  Attributes.bnk_acc_num #
                                                       </td>
                                                       <td valign="top" align="left" style="width: 180px; min-width: 180px; max-width: 180px;">
                                                           #=  Attributes.Description #
                                                       </td>
                                                     </tr>
                                                 </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetBankAccounts">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbBnkAccount" runat="server" EmptyMessage="" Width="110px"
                                                TabIndex="4" AutoPostBack="false" DataValueField="bnk_acc_id" EnableLoadOnDemand="true"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" DropDownWidth="420px"
                                                DataTextField="bnk_acc_code" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                OnClientItemsRequesting="rcbBnkAccount_OnClientItemsRequesting" onkeydown="return rcbBnkAccount_onkeydown(this, event);"
                                                OnClientDropDownClosed="rcbBnkAccount_OnClientDropDownClosed">
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetBankAccounts">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="390px">
                                                        <tr>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrAcc" runat="server" Text="Bank Account"></asp:Label>
                                                            </td>
                                                            <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 180px; min-width: 180px; max-width: 180px;">
                                                                <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table width="390px">
                                                    <tr>
                                                        <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                            #= Text #
                                                        </td>
                                                        <td valign="top" align="left" style="width: 110px; min-width: 110px; max-width: 110px;">
                                                            #=  Attributes.bnk_acc_num #
                                                        </td>
                                                            <td valign="top" align="left" style="width: 180px; min-width: 180px; max-width: 180px;">
                                                            #=  Attributes.Description #
                                                        </td>
                                                    </tr>
                                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblbankAccount" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="bnk_acc_id" UniqueName="bnk_acc_id" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfbnkaccid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblbnkaccIDVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="info" DataType="System.String" FilterControlAltText="Filter info column"
                                        HeaderText="Recipient Email" SortExpression="info" UniqueName="info" FilterControlWidth="90%"
                                        AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInfoVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblinfo" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="pty_name" DataType="System.String" FilterControlAltText="Filter pty_name column"
                                        HeaderText="Recipient Name" SortExpression="pty_name" UniqueName="pty_name" FilterControlWidth="80%"
                                        AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPtyNameVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblptyname" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="rep_des_code" DataType="System.String" FilterControlAltText="Filter rep_des_code column"
                                        AutoPostBackOnFilter="false" HeaderText="Dest Type" SortExpression="rep_des_code"
                                        UniqueName="rep_des_code" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbDestTypefilter" runat="server" Filter="StartsWith" OnClientDropDownClosed="rcbDestTypefilter_OnClientDropDownClosed"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" Width="90px" AutoPostBack="false"
                                                OnClientItemsRequesting="rcbDestType_OnClientItemsRequesting" DropDownWidth="180px"
                                                MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true">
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
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportDestType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbDestType" runat="server" TabIndex="5" MarkFirstMatch="true"
                                                Width="65px" AutoPostBack="false" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                OnClientDropDownClosed="rcbDestType_OnClientDropDownClosed" OnClientItemsRequesting="rcbDestType_OnClientItemsRequesting"
                                                DropDownWidth="180px" OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true"
                                                onkeydown="return rcbDestType_onkeydown(this, event);">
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
                                                Display="Dynamic" ErrorMessage="Please select Dest Type" ForeColor="Red" ValidationGroup="VgSetupSchedule">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lbldesttype" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="des_id" UniqueName="des_id" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfdesid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lbldesttypeVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="fmt_code" DataType="System.String" FilterControlAltText="Filter fmt_code column"
                                        HeaderText="Output Type" SortExpression="fmt_code" UniqueName="fmt_code" FilterControlWidth="75%"
                                        AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbOutputTypefilter" runat="server" Width="100px" DropDownWidth="300px"
                                                Filter="StartsWith" EnableLoadOnDemand="true" AutoPostBack="false" MarkFirstMatch="true"
                                                OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbOptType_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbOutputTypefilter_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table width="250px">
                                                        <tr>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lbloutputdescfilter" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lbldescFilter" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table width="250px">
                                                                <tr>
                                                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                       #= Text #
                                                                    </td>
                                                                      <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportFormat">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbOutputType" runat="server" Width="80px" TabIndex="6"
                                                onkeydown="return rcbOutputType_onkeydown(this, event);" DropDownWidth="300px"
                                                EnableLoadOnDemand="true" AutoPostBack="false" MarkFirstMatch="true" OnClientDropDownClosed="rcbOutputType_OnClientDropDownClosed"
                                                OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbOutputType_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbComboBox_OnClientItemsRequested">
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportFormat">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="250px">
                                                        <tr>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrDesc" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table width="250px">
                                                    <tr>
                                                        <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                            #= Text #
                                                        </td>
                                                            <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                            #= Attributes.description #
                                                        </td>
                                                    </tr>
                                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblReqOutput" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvOutbutType" runat="server" ControlToValidate="rcbOutputType"
                                                Display="Dynamic" ErrorMessage="<br/>Please select Output Type" ForeColor="Red"
                                                ValidationGroup="VgSetupSchedule">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lbloutputtype" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="fmt_id" UniqueName="fmt_id" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hffmtid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lbloutputtypeVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="con_typ_code" DataType="System.String" FilterControlAltText="Filter con_typ_code column"
                                        HeaderText="Contact Type" SortExpression="con_typ_code" UniqueName="con_typ_code"
                                        AutoPostBackOnFilter="false" FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblContypcodeVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblcontypcode" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="inf_typ_code" DataType="System.String" FilterControlAltText="Filter inf_typ_code column"
                                        HeaderText="Contact Method" SortExpression="inf_typ_code" UniqueName="inf_typ_code"
                                        AutoPostBackOnFilter="false" FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblinftypcodeVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblinftypcode" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="effective_date" DataType="System.DateTime"
                                        AutoPostBackOnFilter="false" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                        FilterControlAltText="Filter effective_date column" HeaderText="Effective Date"
                                        SortExpression="effective_date" UniqueName="effective_date">
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" SkinID="NoBold" Width="100px"
                                                TabIndex="7">
                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return diEffDateDate_onkeydown(this, event);">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                Display="Dynamic" ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red"
                                                ValidationGroup="VgSetupSchedule">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="true" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="termination_date" DataType="System.DateTime"
                                        FilterControlWidth="75%" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                        FilterControlAltText="Filter termination_date column" HeaderText="Termination Date"
                                        SortExpression="termination_date" UniqueName="termination_date">
                                        <ItemTemplate>
                                            <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" SkinID="NoBold" Width="100px"
                                                TabIndex="8">
                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="return diTermDateDate_onkeydown(this, event);">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="true" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="sent_by" FilterControlAltText="Filter sent_by column"
                                        AutoPostBackOnFilter="false" HeaderText="Sender Email" SortExpression="sent_by" UniqueName="sent_by"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblSentBy" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbSentBy" runat="server" MaxLength="60" Width="95%" Style="text-transform: uppercase"
                                                TabIndex="9" onkeydown="return rtbSentBy_onkeydown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblReqSentBy" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvSentBy" runat="server" ControlToValidate="rtbSentBy"
                                                Display="Dynamic" ErrorMessage="Please enter Sender Email" ForeColor="Red" ValidationGroup="VgSetupSchedule">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="cc_sender_flag" HeaderText="Send CC?" SortExpression="cc_sender_flag"
                                        UniqueName="cc_sender_flag" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbcc_sender_flag" runat="server" TabIndex="10" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbsenderflag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Repfreq" DataType="System.String" FilterControlAltText="Filter Repfreq column"
                                        HeaderText="Run Frequency" SortExpression="Repfreq" UniqueName="Repfreq" FilterControlWidth="75%"
                                        AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbRunFrequencyfilter" runat="server" EmptyMessage="" Width="120px"
                                                Filter="StartsWith" DropDownWidth="320px" AutoPostBack="false" EnableLoadOnDemand="true"
                                                HighlightTemplatedItems="true" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                OnClientDropDownClosed="rcbRunFrequencyfilter_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                                MarkFirstMatch="true" OnClientItemsRequesting="rcbRunFrequencyfilter_OnClientItemsRequesting">
                                                <HeaderTemplate>
                                                    <table width="270px">
                                                        <tr>
                                                            <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                <asp:Label ID="lblHdrfreq" runat="server" Text="Frequency"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table width="270px">
                                                                <tr>
                                                                    <td align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                       #= Text #
                                                                    </td>
                                                                      <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetRptFrequency">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbRunFrequency" runat="server" Width="130px" DropDownWidth="320px"
                                                AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                OnClientDropDownClosed="rcbRunFrequency_OnClientDropDownClosed" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                TabIndex="11" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                OnClientItemsRequesting="rcbRunFreq_OnClientItemsRequesting" onkeydown="return rcbRunFrequency_onkeydown(this, event);">
                                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetRptFrequency">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table width="270px">
                                                        <tr>
                                                            <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                <asp:Label ID="lblHdrfreq" runat="server" Text="Frequency"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table width="270px">
                                                    <tr>
                                                        <td align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                            #= Text #
                                                        </td>
                                                            <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                            #= Attributes.description #
                                                        </td>
                                                    </tr>
                                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRunReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRunFreq" runat="server" ControlToValidate="rcbRunFrequency"
                                                Display="Dynamic" ErrorMessage="Please select Run Frequency" ForeColor="Red"
                                                ValidationGroup="VgSetupSchedule">
                                            </asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRunFreq" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="sch_rpt_frq_id" UniqueName="sch_rpt_frq_id"
                                        AllowFiltering="false">
                                        <EditItemTemplate>
                                            <asp:HiddenField ID="hfschrptfrqid" runat="server" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRunFreqVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="send_on_date" FilterControlAltText="Filter send_on_date column"
                                        DataType="System.Int32" HeaderText="Send On Date" SortExpression="send_on_date"
                                        UniqueName="send_on_date" AutoPostBackOnFilter="false" FilterControlWidth="60%"
                                        CurrentFilterFunction="EqualTo">
                                        <ItemTemplate>
                                            <asp:Label ID="lblsend_on_date" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbsend_on_date" runat="server" MaxLength="5" SkinID="NoBold"
                                                IncrementSettings-InterceptArrowKeys="false" Width="100%" Style="text-align: right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptMouseWheel="false"
                                                onkeydown="return rtbSendOnDate_onkeydown(this, event);" TabIndex="12">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="email_subject" FilterControlAltText="Filter email_subject column"
                                        FilterControlWidth="80%" HeaderText="Email Subject" SortExpression="email_subject"
                                        AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" UniqueName="email_subject">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkEmailSubj" runat="server" Width="20px" ForeColor="Blue" Style="text-transform: uppercase"
                                                OnClientClick="return lnkEmailSubj_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbEmailSubject" runat="server" SkinID="NoBold" Width="100%"
                                                MaxLength="100" Style="text-transform: uppercase" TextMode="MultiLine" onkeydown="return rtbEmailSub_onkeydown(this,event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="13">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                        AutoPostBackOnFilter="false" DataType="System.String" HeaderText="Group Name"
                                        SortExpression="name" UniqueName="name" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lblNameVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblname" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                        HeaderText="Reporting Loc Desc" SortExpression="description" UniqueName="description"
                                        AutoPostBackOnFilter="false" DataType="System.String" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith">
                                        <ItemTemplate>
                                            <asp:Label ID="lbldescVal" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lbldescription" runat="server" SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="DeleteCommandColumn">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:HiddenField ID="hfSchSelID" runat="server" />
                        <uc:ucHotKeys ID="ucHotKeys" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwEmailSubj" runat="server" Title="Email Subject" Width="600px"
                            Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
                            <ContentTemplate>
                                <table id="tblEmailSubj" runat="server" width="575px">
                                    <tr>
                                        <td runat="server" style="padding-left: 10px">
                                            <asp:Label ID="lblEmailSubj" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadListBox ID="rlbSchedule" runat="server" Style="display: none;">
                        </telerik:RadListBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgSchStatus" runat="server" Width="100%" GroupPanelPosition="Top"
                            AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="50" AllowSorting="true"
                            AllowFilteringByColumn="true" IsExporting="False" AllowMultiColumnSorting="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgSchStatus_OnCommand" OnRowDataBound="rgSchStatus_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="Sent_id,Sent_type, Period_from, Period_to,Sch_txn_id,Calling_type"
                                AllowMultiColumnSorting="true">
                                <Columns>
                                    <telerik:GridTemplateColumn UniqueName="ViewSch" AllowFiltering="false">
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="Sent_Date" DataType="System.String" FilterControlAltText="Filter Sent_Date column"
                                        HeaderText="Sent On" SortExpression="Sent_Date" UniqueName="Sent_Date" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Sent_status" FilterControlAltText="Filter Sent_status column"
                                        HeaderText="Status" SortExpression="Sent_status" UniqueName="Sent_status" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Sent_type" DataType="System.String" FilterControlAltText="Filter Sent_type column"
                                        HeaderText="Report Name" SortExpression="Sent_type" UniqueName="Sent_type" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Bill_status" FilterControlAltText="Filter Bill_status column"
                                        HeaderText="Bill" SortExpression="Bill_status" UniqueName="Bill_status" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Sent_id" DataType="System.Int16" FilterControlAltText="Filter Sent_id column"
                                        HeaderText="ID" SortExpression="Sent_id" UniqueName="Sent_id" FilterControlWidth="80%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn DataField="Period_from" DataType="System.DateTime" FilterControlAltText="Filter Period_from column"
                                        HeaderText="Period from" SortExpression="Period_from" UniqueName="Period_from"
                                        CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                        DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                        EnableTimeIndependentFiltering="true">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="Period_to" DataType="System.DateTime" FilterControlAltText="Filter Period_to column"
                                        HeaderText="Period to" SortExpression="Period_to" UniqueName="Period_to" CurrentFilterFunction="EqualTo"
                                        PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                        DataFormatString="{0:MM-dd-yyyy}" EnableTimeIndependentFiltering="true">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="Sent_to" FilterControlAltText="Filter Sent_to column"
                                        HeaderText="Recipient" SortExpression="Sent_to" UniqueName="Sent_to" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Sch_txn_id" DataType="System.Int32" FilterControlAltText="Filter Sch_txn_id column"
                                        HeaderText="Txn ID" SortExpression="Sch_txn_id" UniqueName="Sch_txn_id" FilterControlWidth="80%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwScheduleSave" runat="server" Behaviors="Close,Move" Modal="true"
                            AutoSize="false" Width="820px" Height="380px" VisibleStatusbar="false" OnClientClose="rwScheduleSave_OnClientClose">
                            <ContentTemplate>
                                <table id="tblEditSchedule" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 75px;">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group #:"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Group" Style="cursor: pointer" Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" EmptyMessage="Select" Width="120px"
                                                            TabIndex="1" DropDownWidth="1100px" AutoPostBack="false" EnableLoadOnDemand="true"
                                                            HighlightTemplatedItems="true" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                            OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed"
                                                            OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                            onkeydown="return rcbGroup_onkeydown(this, event);">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetGroupName">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="980px">
                                                                    <tr>
                                                                        <td style="width: 60px; min-width: 60px; max-width: 60px;">
                                                                            <asp:Label ID="lblGroup" runat="server" Text="Group #"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblHdrLoc" runat="server" Text="Location"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 170px; min-width: 170px; max-width: 170px;">
                                                                            <asp:Label ID="lblCbPtyName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                            <asp:Label ID="lblContactType" runat="server" Text="Contact Type"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblMethod" runat="server" Text="Method"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 90px; min-width: 90px; max-width: 90px;">
                                                                            <asp:Label ID="lblCbEffDate" runat="server" Text="Effective Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                            <asp:Label ID="lblCbTermDate" runat="server" Text="Termination Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 160px; min-width: 160px; max-width: 160px;">
                                                                            <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="980px">
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 60px; min-width: 60px; max-width: 60px;">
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
                                                                        <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                        #= Attributes.inf_typ_code #
                                                                    </td>                                                        
                                                                    <td valign="top" align="left" style="width: 90px; min-width: 90px; max-width: 90px;">
                                                                        #= Attributes.effective_date #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                        #= Attributes.termination_date #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 160px; min-width: 160px; max-width: 160px;">
                                                                        #= Attributes.info #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top" style="width: 120px">
                                                        <asp:Label ID="lblloc" runat="server" Text="Reporting Location:"></asp:Label>
                                                    </td>
                                                    <td colspan="4" valign="top" style="width: 115px;">
                                                        <telerik:RadTextBox ID="rtbRepLoc" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="return PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 70px;">
                                                        <asp:Label ID="lblRepLoc" runat="server" Text="Rep Loc?: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 60px;">
                                                        <asp:CheckBox ID="cbRepLoc" runat="server" TabIndex="2" />
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblRepname" runat="server" Text="Report Name: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbRprtName" runat="server" TabIndex="3" MarkFirstMatch="true"
                                                            Width="120px" AutoPostBack="false" OnClientItemsRequesting="rcbReportName_OnClientItemsRequesting"
                                                            OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="780px" EnableLoadOnDemand="true"
                                                            OnClientDropDownClosed="rcbRprtName_OnClientDropDownClosed" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                            OnClientSelectedIndexChanged="rcbRprtName_OnClientSelectedIndexChanged" onkeydown="return rcbRprtName_onkeydown(this, event);">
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
                                                        <asp:RequiredFieldValidator ID="rfvReportCode" runat="server" ControlToValidate="rcbRprtName"
                                                            InitialValue="" Display="Dynamic" ErrorMessage="Please select Report Name" ForeColor="Red"
                                                            ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 116px;">
                                                        <asp:Label ID="lblSendNew" runat="server" Text="Send New?"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 120px;">
                                                        <asp:CheckBox ID="cbSendNew" runat="server" TabIndex="4" />
                                                    </td>
                                                    <td valign="top" style="white-space: nowrap; width: 110px;">
                                                        <asp:Label ID="lblBankAcc" runat="server" Text="Bank Account: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="white-space: nowrap; width: 160px;">
                                                        <telerik:RadComboBox ID="rcbBankAcc" runat="server" EmptyMessage="" Width="120px"
                                                            TabIndex="5" AutoPostBack="false" Filter="StartsWith" EnableLoadOnDemand="true"
                                                            OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" DropDownWidth="420px"
                                                            onkeydown="return rcbBankAcc_onkeydown(this, event);" OnClientKeyPressing="OnClientKeyPressing"
                                                            MarkFirstMatch="true" OnClientItemsRequesting="rcbBankAcc_OnClientItemsRequesting">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetBankAccounts">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="390px">
                                                                    <tr>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblHdrAcc" runat="server" Text="Bank Account"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                            <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 180px; min-width: 180px; max-width: 180px;">
                                                                            <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="390px">
                                                                <tr>
                                                                    <td valign="top" align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                       #= Text #
                                                                    </td>
                                                                    <td valign="top" align="left" style="width: 110px; min-width: 110px; max-width: 110px;">
                                                                       #=  Attributes.bnk_acc_num #
                                                                    </td>
                                                                     <td valign="top" align="left" style="width: 180px; min-width: 180px; max-width: 180px;">
                                                                       #=  Attributes.Description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblContactInfo" runat="server" Text="Recipient Email: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 265px;">
                                                        <telerik:RadTextBox ID="rtbContactinfo" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                            Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td colspan="2" valign="top" style="width: 135px;">
                                                        <asp:Label ID="lblRecpName" runat="server" Text="Recipient Name:"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 260px;">
                                                        <telerik:RadTextBox ID="rtbReceipientName" runat="server" Width="235px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblDestType" runat="server" Text="Dest Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbDestiType" runat="server" TabIndex="6" MarkFirstMatch="true"
                                                            OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" Width="120px" AutoPostBack="false"
                                                            OnClientItemsRequesting="rcbDestType_OnClientItemsRequesting" DropDownWidth="180px"
                                                            OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true" onkeydown="return rcbDestiType_onkeydown(this, event);">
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
                                                        <asp:RequiredFieldValidator ID="rfvDestType" runat="server" ControlToValidate="rcbDestiType"
                                                            Display="Dynamic" ErrorMessage="Please select Dest Type" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblOutType" runat="server" Text="Output Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 135px;">
                                                        <telerik:RadComboBox ID="rcbOutput" runat="server" Width="120px" TabIndex="7" DropDownWidth="300px"
                                                            EnableLoadOnDemand="true" AutoPostBack="false" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            OnClientItemsRequesting="rcbOptType_OnClientItemsRequesting" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                            onkeydown="return rcbOutput_onkeydown(this, event);">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetReportFormat">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="250px">
                                                                    <tr>
                                                                        <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                            <asp:Label ID="lblHdrDesc" runat="server" Text="Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="250px">
                                                                <tr>
                                                                    <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                       #= Text #
                                                                    </td>
                                                                      <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblReqOutput" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvOutbutType" runat="server" ControlToValidate="rcbOutput"
                                                            Display="Dynamic" ErrorMessage="Please select Output Type" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 110px;">
                                                        <asp:Label ID="lblConType" runat="server" Text="Contact Type: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbContactType" runat="server" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="return PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblContactMethod" runat="server" Text="Contact Method: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbContactMethod" runat="server" Width="130px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="return PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Effective Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 135px;">
                                                        <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="120px">
                                                            <DateInput ID="diEffDateDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="8" onkeydown="return diEffDate_onkeydown(this, event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Effective Date" ForeColor="Red"
                                                            ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 110px;">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Termination Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 150px;">
                                                        <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="120px">
                                                            <DateInput ID="diTerminationDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="9" onkeydown="return diTermDate_onkeydown(this, event);">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblSentBy" runat="server" Text="Sender Email: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadTextBox ID="rtbSentByWin" runat="server" MaxLength="60" Width="130px"
                                                            TabIndex="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="return rtbSentByWin_onkeydown(this, event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqSentBy" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSentByWin" runat="server" ControlToValidate="rtbSentByWin"
                                                            Display="Dynamic" ErrorMessage="Please enter Sender Email" ForeColor="Red" ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="white-space: nowrap; width: 96px;">
                                                        <asp:Label ID="lblSendCC" runat="server" Text="Send CC?"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top" style="width: 140px;">
                                                        <asp:CheckBox ID="cbsendCC" runat="server" TabIndex="11" />
                                                    </td>
                                                    <td valign="top" style="width: 110px;">
                                                        <asp:Label ID="lblRunFreq" runat="server" Text="Run Frequency: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadComboBox ID="rcbRunFreq" runat="server" EmptyMessage="Select" Width="120px"
                                                            DropDownWidth="320px" AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                            OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" TabIndex="12" OnClientKeyPressing="OnClientKeyPressing"
                                                            MarkFirstMatch="true" OnClientItemsRequesting="rcbRunFrequency_OnClientItemsRequesting"
                                                            onkeydown="return rcbRunFreq_onkeydown(this, event);">
                                                            <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetRptFrequency">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="270px">
                                                                    <tr>
                                                                        <td style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                            <asp:Label ID="lblHdrfreq" runat="server" Text="Frequency"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table width="270px">
                                                                <tr>
                                                                    <td align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                       #= Text #
                                                                    </td>
                                                                      <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                        #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRunReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvRunFreq" runat="server" ControlToValidate="rcbRunFreq"
                                                            Display="Dynamic" ErrorMessage="Please select Run Frequency" ForeColor="Red"
                                                            ValidationGroup="VgSetupSchedule"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblSendOnDate" runat="server" Text="Send On Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px;">
                                                        <telerik:RadNumericTextBox ID="rntbSendOnDate" runat="server" MaxLength="5" SkinID="NoBold"
                                                            IncrementSettings-InterceptArrowKeys="false" Width="130px" Style="text-align: right"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptMouseWheel="false"
                                                            onkeydown="return rntbSendOnDateWin_onkeydown(this, event);" TabIndex="13">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblEmailSub" runat="server" Text="Email Subject: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 400px;">
                                                        <telerik:RadTextBox ID="rtbEmailSub" runat="server" Width="375px" TabIndex="14" MaxLength="100"
                                                            Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="return rtbEmailSubject_onkeydown(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Group Name: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 265px;">
                                                        <telerik:RadTextBox ID="rtbGroup" runat="server" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top" style="width: 135px;">
                                                        <asp:Label ID="lblLocDesc" runat="server" Text="Reporting Loc Desc: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 260px;">
                                                        <telerik:RadTextBox ID="rtbReportingLocation" runat="server" Width="235px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr align="center">
                                                    <td width="280px"></td>
                                                    <td colspan="7" align="center" valign="top">
                                                        <telerik:RadButton ID="rbSchSave" runat="server" Text="Save" AutoPostBack="false"
                                                            OnClientClicked="rbSchSave_OnClientClicked" TabIndex="15" Width="100px" ValidationGroup="VgSetupSchedule"
                                                            OnClientClicking="rbSchSave_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbSchCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="16" Width="100px" OnClientClicked="rbSchCancel_OnClientClicked">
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
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwGroups" runat="server" Width="1000px" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Modal="true" Height="200px" VisibleStatusbar="false"
                            Title="Group">
                            <ContentTemplate>
                                <table id="tblFindGroup" runat="server">
                                    <tr>
                                        <td align="center">
                                            <telerik:RadGrid ID="rgFindGroup" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                                Height="150px" Width="975px" AllowMultiRowSelection="false">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings ClientEvents-OnCommand="rgFindGroup_OnCommand" ClientEvents-OnGridCreated="rgFindGroup_GridCreated"
                                                    ClientEvents-OnRowSelected="rgFindGroup_OnRowSelected">
                                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                    TableLayout="Auto" ClientDataKeyNames="grp_id" DataKeyNames="grp_id" Width="900px">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group #" UniqueName="grp_num"
                                                            FilterControlAltText="Filter grp_num column" SortExpression="grp_num" HeaderStyle-Font-Bold="true"
                                                            ItemStyle-VerticalAlign="Top" FilterControlWidth="80px" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px" CurrentFilterFunction="StartsWith"
                                                            ItemStyle-HorizontalAlign="Left" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Location" DataField="rep_loc_code" UniqueName="rep_loc_code"
                                                            FilterControlAltText="Filter rep_loc_code column" SortExpression="rep_loc_code"
                                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                                            HeaderStyle-Width="130px" ItemStyle-Width="130px" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" FilterControlWidth="90px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" UniqueName="fid_ssn"
                                                            FilterControlAltText="Filter fid_ssn column" SortExpression="fid_ssn" HeaderStyle-Font-Bold="true"
                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="130px"
                                                            ItemStyle-Width="130px" HeaderStyle-HorizontalAlign="Center" FilterControlWidth="90px"
                                                            ItemStyle-HorizontalAlign="Left" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Name" DataField="FullName" UniqueName="FullName"
                                                            SortExpression="FullName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            FilterControlAltText="Filter FullName column" HeaderStyle-Width="235px" ItemStyle-Width="235px"
                                                            ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" FilterControlWidth="195px"
                                                            ItemStyle-HorizontalAlign="Left" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Contact Type" DataField="con_typ_code" UniqueName="con_typ_code"
                                                            SortExpression="con_typ_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            FilterControlAltText="Filter con_typ_code column" HeaderStyle-Width="180px" ItemStyle-Width="180px"
                                                            ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" FilterControlWidth="140px"
                                                            ItemStyle-HorizontalAlign="Left" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Method" DataField="inf_typ_code" UniqueName="inf_typ_code"
                                                            SortExpression="inf_typ_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            FilterControlAltText="Filter inf_typ_code column" HeaderStyle-Width="130px" ItemStyle-Width="130px"
                                                            ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" FilterControlWidth="90px"
                                                            ItemStyle-HorizontalAlign="Left" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Effective Date" PickerType="None"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="100px" DataType="System.DateTime"
                                                            FilterControlAltText="Filter effective_date column" SortExpression="effective_date"
                                                            AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                            CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Termination Date" PickerType="None"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="100px" DataType="System.DateTime"
                                                            FilterControlAltText="Filter termination_date column" SortExpression="termination_date"
                                                            AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                            CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn HeaderText="Type" DataField="info" UniqueName="info" SortExpression="info"
                                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-Width="180px"
                                                            FilterControlAltText="Filter info column" ItemStyle-Width="180px" ItemStyle-Wrap="false"
                                                            HeaderStyle-HorizontalAlign="Center" FilterControlWidth="120px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Left">
                                                        </telerik:GridBoundColumn>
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
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfSchView" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
            <asp:HiddenField ID="hfPdfFlag" runat="server" Value="" />
            <asp:HiddenField ID="hfExcelFlag" runat="server" Value="" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <telerik:RadButton ID="rbBillPDFFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
