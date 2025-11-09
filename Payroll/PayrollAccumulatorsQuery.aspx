<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollAccumulatorsQuery.aspx.vb"
    Inherits="Payroll_PayrollAccumulatorsQuery" %>

<%@ Register Src="~/Tools/Payroll/ucPayrollGroups.ascx" TagName="ucPayrollGroups"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollAccumQuery" runat="server">
    <telerik:RadScriptManager ID="rsmPayrollAccumulatorsQuery" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPayrollAccumulatorsQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPayrollAccumulatorsQuery" runat="server">
        <script type="text/javascript" language="javascript">

            var AccAjax = "Y";
            var bucktransAjax = "Y";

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

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgEmployees.ClientID%>").get_element(), "lnkEmpShowHideFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgEmployees.ClientID%>").get_element(), "lnkEmpShowHideFilter").click();
                    BindrgEmpEmptyGrid();
                }
                if ($telerik.findElement($find("<%= rgAccumulators.ClientID%>").get_element(), "lnkAccShowHideFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgAccumulators.ClientID%>").get_element(), "lnkAccShowHideFilter").click();
                    BindrgAccEmptyGrid();
                }
                if ($telerik.findElement($find("<%= rgBuckets.ClientID%>").get_element(), "lnkBucketsShowHideFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgBuckets.ClientID%>").get_element(), "lnkBucketsShowHideFilter").click();
                    BindrgBucketEmptyGrid();
                }
                if ($telerik.findElement($find("<%= rgTransactions.ClientID%>").get_element(), "lnkTransShowHideFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgTransactions.ClientID%>").get_element(), "lnkTransShowHideFilter").click();
                    BindrgTransEmptyGrid();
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }


            function imgFindGroups_OnClientClick(sender) {
                ucPaySearchGroup("N");
                return false;
            }

            function ucPayGroupResult(GrpID, ClientPayInfoID, GrpNum, LegalName) {
                document.getElementById("<%= hfClientPayInfoID.ClientID %>").value = ClientPayInfoID;
                $find("<%= rtbGroupNum.ClientID%>").set_value(GrpNum);
                $find("<%= rtbLegalName.ClientID%>").set_value(LegalName);
                BindrgEmployees();
            }

            //---------------------------------------------------------Employees-------------------------------------------//

            function rgEmployees_OnGridCreated(sender, args) {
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
                decidedHt = decidedHt * 0.18;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgEmployees_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfClientPayInfoID.ClientID %>").value != "") {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page") {
                        $find("<%= rgEmployees.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindrgEmployees();
                    }
                }
                else {
                    BindrgEmpEmptyGrid();
                }
            }

            function BindrgEmpEmptyGrid() {
                var rgEmployees = $find("<%= rgEmployees.ClientID%>").get_masterTableView();
                rgEmployees.clearSelectedItems();
                rgEmployees.set_virtualItemCount(0);
                rgEmployees.set_dataSource(new Array());
                rgEmployees.dataBind();
                rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID%>"), '');
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");   
            }

            function rgEmployees_OnRowSelecting(sender, args) {
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                document.getElementById("<%= hfSelEmployee.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("emp_pay_info_id");
                AccAjax = "Y";
                BindrgAccumulator();
            }

            function BindrgEmployees(sender, args) {
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                PageMethods.GetEmployee(document.getElementById("<%= hfClientPayInfoID.ClientID %>").value,
                                        $find("<%= rgEmployees.ClientID %>").get_masterTableView().get_currentPageIndex(),
                                        $find("<%= rgEmployees.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                        $find("<%= rgEmployees.ClientID%>").get_masterTableView().get_filterExpressions().toList(), GetEmployeeSuccess, GetEmployeeFailure);
                return false;
            }

            function GetEmployeeSuccess(GetEmp) {
                var rgEmployees = $find("<%= rgEmployees.ClientID%>").get_masterTableView();
                if (GetEmp.length > 0) {
                    if (GetEmp[0].ErrMsg == "SUCCESS") {
                        rgEmployees.set_virtualItemCount(GetEmp[0].RowCount);
                        rgEmployees.set_dataSource(GetEmp);
                        rgEmployees.clearSelectedItems();
                        rgEmployees.dataBind();
                        rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID%>"), '');
                        if (rgEmployees.get_selectedItems().length == 0)
                            rgEmployees.selectItem(rgEmployees.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(GetEmp[0].ErrMsg);
                    }
                }
                else {
                    BindrgEmpEmptyGrid();
                    BindrgAccEmptyGrid();
                    BindrgBucketEmptyGrid();
                    BindrgTransEmptyGrid();
                }
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");       
            }

            function GetEmployeeFailure(result) {
                alert(result.get_message());
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
            }

            function lnkEmpShowHideFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgEmployees.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgEmployees.ClientID%>").get_element(), "lnkEmpClearFilter").style.display = "";
                    rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID%>"), '');

                }
                else {
                    $find("<%= rgEmployees.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgEmployees.ClientID%>").get_element(), "lnkEmpClearFilter").style.display = "none";
                    ClearFilterEmp();
                }
                return false;
            }

            function lnkEmpClearFilter_OnClientClick(sender, args) {
                ClearFilterEmp();
                return false;
            }

            function ClearFilterEmp(sender, args) {
                var rgEmployees = $find("<%= rgEmployees.ClientID%>");
                var filterRow = $telerik.$(rgEmployees.get_element()).find(".rgFilterRow");
                var ssn = $telerik.findElement(filterRow[0], "ssn");
                var EmpName = $telerik.findElement(filterRow[0], "EmpName");
                var employee_status = $telerik.findElement(filterRow[0], "employee_status");
                var filing_status_type = $telerik.findElement(filterRow[0], "filing_status_type");
                var federal_calc_method = $telerik.findElement(filterRow[0], "federal_calc_method");
                var state_calc_method = $telerik.findElement(filterRow[0], "state_calc_method");
                var suta_state = $telerik.findElement(filterRow[0], "suta_state");
                var county_name = $telerik.findElement(filterRow[0], "county_name");
                var municipality_name = $telerik.findElement(filterRow[0], "municipality_name");
                var school_District_name = $telerik.findElement(filterRow[0], "school_District_name");

                rgEmployees.get_masterTableView().get_filterExpressions().clear();

                if (ssn.value != "" || EmpName.value != "" || employee_status.value != "" || filing_status_type.value != "" || federal_calc_method.value != ""
                        || state_calc_method.value != "" || suta_state.value != "" || county_name.value != "" || municipality_name.value != "" || school_District_name.value != "") {
                    if (document.getElementById("<%= hfClientPayInfoID.ClientID%>").value != "") {
                        BindrgEmployees();
                    }
                    else {
                        BindrgEmpEmptyGrid();
                    }
                }
                ssn.value = "";
                EmpName.value = "";
                employee_status.value = "";
                filing_status_type.value = "";
                federal_calc_method.value = "";
                state_calc_method.value = "";
                suta_state.value = "";
                county_name.value = "";
                municipality_name.value = "";
                school_District_name.value = "";
            }

            function imgEmpRefresh_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfClientPayInfoID.ClientID%>").value != "") {
                    BindrgEmployees();
                }
                else {
                    BindrgEmpEmptyGrid();
                }
                return false;
            }

            //----------------------------------------------Accumulator------------------------------------------//

            function rgAccumulators_OnGridCreated(sender, args) {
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
                decidedHt = decidedHt * 0.29;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgAccumulators_OnCommand(sender, args) {
                args.set_cancel(true);
                if ($find("<%= rgEmployees.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        $find("<%= rgAccumulators.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                        AccAjax = "Y";
                        BindrgAccumulator();
                    }
                }
                else {
                    BindrgAccEmptyGrid();
                }
            }

            function rgAccumulators_OnRowSelecting(sender, args) {
                if (AccAjax == "") {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }              
                document.getElementById("<%= hfSelAccumulator.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("PAY_ACC_ID");
                BindrgBuckets();
                BindrgTrans();
                AccAjax = "";
                bucktransAjax = "Y";
            }

            function BindrgAccEmptyGrid() {
                var rgAccumulators = $find("<%= rgAccumulators.ClientID%>").get_masterTableView();
                rgAccumulators.clearSelectedItems();
                rgAccumulators.set_dataSource(new Array());
                rgAccumulators.dataBind();
                rgAccumulators_OnGridCreated($find("<%= rgAccumulators.ClientID%>"), '');
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");   
            }

            function BindrgAccumulator(sender, args) {                
                PageMethods.GetAccumulator(document.getElementById("<%= hfSelEmployee.ClientID%>").value,
                                               $find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                               $find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                                               GetAccumulatorSuccess, GetAccumulatorFailre);
                return false;
            }

            function GetAccumulatorSuccess(GetAcc) {
                var rgAccumulators = $find("<%= rgAccumulators.ClientID%>").get_masterTableView();
                if (GetAcc.length > 0) {
                    if (GetAcc[0].ErrMsg == "SUCCESS") {
                        rgAccumulators.set_dataSource(GetAcc);
                        rgAccumulators.clearSelectedItems();
                        rgAccumulators.dataBind();
                        rgAccumulators_OnGridCreated($find("<%= rgAccumulators.ClientID%>"), '');
                        if (rgAccumulators.get_selectedItems().length == 0)
                            rgAccumulators.selectItem(rgAccumulators.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(GetAcc[0].ErrMsg);
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                    }
                }
                else {
                    BindrgAccEmptyGrid();
                    BindrgBucketEmptyGrid();
                    BindrgTransEmptyGrid();
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
            }

            function GetAccumulatorFailre(result) {
                alert(result.get_message());
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
            }

            function lnkAccShowHideFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgAccumulators.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgAccumulators.ClientID%>").get_element(), "lnkAccClearFilter").style.display = "";
                    rgAccumulators_OnGridCreated($find("<%= rgAccumulators.ClientID%>"), '');

                }
                else {
                    $find("<%= rgAccumulators.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgAccumulators.ClientID%>").get_element(), "lnkAccClearFilter").style.display = "none";
                    ClearFilterAccumulator();
                }
                return false;
            }

            function lnkAccClearFilter_OnClientClick(sender, args) {
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                AccAjax = "Y";
                ClearFilterAccumulator();
                return false;
            }

            function ClearFilterAccumulator(sender, args) {
                var rgAccumulators = $find("<%= rgAccumulators.ClientID%>");
                var filterRow = $telerik.$(rgAccumulators.get_element()).find(".rgFilterRow");
                var ACCUM_FOR = $telerik.findElement(filterRow[0], "ACCUM_FOR");
                var L_CODE = $telerik.findElement(filterRow[0], "L_CODE");
                var L_CONTEXT = $telerik.findElement(filterRow[0], "L_CONTEXT");

                rgAccumulators.get_masterTableView().get_filterExpressions().clear();

                if (ACCUM_FOR.value != "" || L_CODE.value != "" || L_CONTEXT.value != "") {
                    if (document.getElementById("<%= hfClientPayInfoID.ClientID%>").value != "") {
                        BindrgAccumulator();
                    }
                    else {
                        BindrgAccEmptyGrid();
                    }
                }
                else {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                ACCUM_FOR.value = "";
                L_CODE.value = "";
                L_CONTEXT.value = "";
            }

            function imgAccRefresh_OnClientClick(sender, args) {
                var rgEmployees = $find("<%= rgEmployees.ClientID%>").get_masterTableView();
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                if (rgEmployees.get_selectedItems().length == 0) {
                    BindrgAccEmptyGrid();
                }
                else {
                    BindrgAccumulator();
                    AccAjax = "Y";
                }
                return false;
            }

            //----------------------------------------------Buckets-----------------------------------------------//

            function rgBuckets_onGridCreated(sender, args) {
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
                decidedHt = decidedHt * 0.29;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgBuckets_OnCommand(sender, args) {
                args.set_cancel(true);
                if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        $find("<%= rgBuckets.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                        BindrgBuckets();
                    }
                }
                else {
                    BindrgBucketEmptyGrid();
                }
            }

            function BindrgBucketEmptyGrid() {
                var rgBuckets = $find("<%= rgBuckets.ClientID%>").get_masterTableView();
                rgBuckets.clearSelectedItems();
                rgBuckets.set_dataSource(new Array());
                rgBuckets.dataBind();
                rgBuckets_onGridCreated($find("<%= rgBuckets.ClientID%>"), '');
                if (bucktransAjax == "N") {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                else {
                    bucktransAjax = "N";
                }
            }

            function lnkBucketsShowHideFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgBuckets.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgBuckets.ClientID%>").get_element(), "lnkBucketsClearFilter").style.display = "";
                    rgBuckets_onGridCreated($find("<%= rgBuckets.ClientID%>"), '');
                }
                else {
                    $find("<%= rgBuckets.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgBuckets.ClientID%>").get_element(), "lnkBucketsClearFilter").style.display = "none";
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                    ClearFilterBuckets();
                }
                return false;
            }

            function lnkBucketsClearFilter_OnClientClick(sender, args) {
                if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                ClearFilterBuckets();
                return false;
            }

            function ClearFilterBuckets() {
                var rgBuckets = $find("<%= rgBuckets.ClientID%>");
                var filterRow = $telerik.$(rgBuckets.get_element()).find(".rgFilterRow");
                var bucket_year = $telerik.findElement(filterRow[0], "bucket_year");
                var bucket_type = $telerik.findElement(filterRow[0], "bucket_type");
                var amount = $telerik.findElement(filterRow[0], "amount");
                var subject_wages = $telerik.findElement(filterRow[0], "subject_wages");
                var units = $telerik.findElement(filterRow[0], "units");
                var gross_wages = $telerik.findElement(filterRow[0], "gross_wages");
                var bucket_number = $telerik.findElement(filterRow[0], "bucket_number");

                rgBuckets.get_masterTableView().get_filterExpressions().clear();

                if (bucket_year.value != "" || bucket_type.value != "" || amount.value != "" || subject_wages.value != "" || units.value != "" || gross_wages.value != "" || bucket_number.value != "") {
                    if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        BindrgBuckets();
                    }
                    else {
                        BindrgBucketEmptyGrid();
                    }
                }
                else {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                bucket_year.value = "";
                bucket_type.value = "";
                amount.value = "";
                subject_wages.value = "";
                units.value = "";
                gross_wages.value = "";
                bucket_number.value = "";
            }

            function BindrgBuckets(sender, args) {
                PageMethods.GetBuckets(document.getElementById("<%= hfSelAccumulator.ClientID%>").value,
                                       $find("<%= rgBuckets.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                       $find("<%= rgBuckets.ClientID%>").get_masterTableView().get_filterExpressions().toList(), GetBucketsSuccess, GetBucketsFailre);
                return false;
            }

            function GetBucketsSuccess(GetBuc) {
                var rgBuckets = $find("<%= rgBuckets.ClientID%>").get_masterTableView();
                if (GetBuc.length > 0) {
                    if (GetBuc[0].ErrMsg == "SUCCESS") {
                        rgBuckets.set_dataSource(GetBuc);
                        rgBuckets.clearSelectedItems();
                        rgBuckets.dataBind();
                        rgBuckets_onGridCreated($find("<%= rgBuckets.ClientID%>"), '');
                        if (rgBuckets.get_selectedItems().length == 0)
                            rgBuckets.selectItem(rgBuckets.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(GetBuc[0].ErrMsg);
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                    }
                }
                else {
                    BindrgBucketEmptyGrid();
                    return false;
                }
                if (bucktransAjax == "N") {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                else {
                    bucktransAjax = "N";
                }
            }

            function GetBucketsFailre(result) {
                alert(result.get_message());
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
            }

            function imgBucketRefresh_OnClientClick(sender, args) {
                var rgAccumulators = $find("<%= rgAccumulators.ClientID%>").get_masterTableView();
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                if (rgAccumulators.get_selectedItems().length == 0) {
                    BindrgBucketEmptyGrid();
                }
                else {
                    BindrgBuckets();
                }
                return false;
            }

            //-------------------------------------------------------Transaction-------------------------------------//

            function rgTransactions_OnGridCreated(sender, args) {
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
                decidedHt = decidedHt * 0.20;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgTransactions_OnCommand(sender, args) {
                args.set_cancel(true);
                if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        $find("<%= rgTransactions.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                        BindrgTrans();
                    }
                }
                else {
                    BindrgTransEmptyGrid();
                }
            }

            function rgTransactions_OnRowDataBound(sender, args) {
                var active_flag = args.get_dataItem()["active_flag"];
                var cbActive = args.get_item().findElement("cbActive");
                if (cbActive != null) {
                    if (active_flag == "Y") {
                        cbActive.checked = true;
                    }
                    else {
                        cbActive.checked = false;
                    }
                }
            }

            function BindrgTransEmptyGrid() {
                var rgTransactions = $find("<%= rgTransactions.ClientID%>").get_masterTableView();
                rgTransactions.clearSelectedItems();
                rgTransactions.set_dataSource(new Array());
                rgTransactions.dataBind();
                rgTransactions_OnGridCreated($find("<%= rgTransactions.ClientID%>"), '');
                if (bucktransAjax == "N") {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                else {
                    bucktransAjax = "N";
                }
            }

            function lnkTransShowHideFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgTransactions.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgTransactions.ClientID%>").get_element(), "lnkTransClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgTransactions.CLientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgTransactions.ClientID%>").get_element(), "lnkTransClearFilter").style.display = "none";
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                    ClearFilterTrans();
                }
                return false;
            }

            function lnkTransClearFilter_OnClientClick(sender, args) {
                if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                ClearFilterTrans();
                return false;
            }

            function ClearFilterTrans() {
                var rgTransactions = $find("<%= rgTransactions.ClientID%>");
                var filterRow = $telerik.$(rgTransactions.get_element()).find(".rgFilterRow");
                var txn_type = $telerik.findElement(filterRow[0], "txn_type");
                var check_date = $telerik.findElement(filterRow[0], "check_date");
                var amount = $telerik.findElement(filterRow[0], "amount");
                var units = $telerik.findElement(filterRow[0], "units");
                var subject_wages = $telerik.findElement(filterRow[0], "subject_wages");
                var gross_wages = $telerik.findElement(filterRow[0], "gross_wages");
                var rcbActiveFlag = $telerik.findControl(filterRow[0], "rcbActiveFlag");
                var comments = $telerik.findElement(filterRow[0], "comments");

                rgTransactions.get_masterTableView().get_filterExpressions().clear();

                if (txn_type.value != "" || check_date.value != "" || amount.value != "" || units.value != "" || subject_wages.value != "" || gross_wages.value != "" || rcbActiveFlag.get_value() != "All" || comments.value != "") {
                    if ($find("<%= rgAccumulators.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        BindrgTrans();
                    }
                    else {
                        BindrgTransEmptyGrid();
                    }
                }
                else {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                txn_type.value = "";
                check_date.value = "";
                amount.value = "";
                units.value = "";
                subject_wages.value = "";
                gross_wages.value = "";
                if (rcbActiveFlag.get_value() != "All") {
                    rcbActiveFlag.findItemByText("All").select();
                }
                comments.value = "";
            }

            function BindrgTrans(sender, args) {
                PageMethods.GetTrans(document.getElementById("<%= hfSelAccumulator.ClientID%>").value,
                                       $find("<%= rgTransactions.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                       $find("<%= rgTransactions.ClientID%>").get_masterTableView().get_filterExpressions().toList(), GetTransSuccess, GetTransFailure);
                return false;
            }

            function GetTransSuccess(GetTransac) {
                var rgTransactions = $find("<%= rgTransactions.ClientID%>").get_masterTableView();
                if (GetTransac.length > 0) {
                    if (GetTransac[0].ErrMsg == "SUCCESS") {
                        rgTransactions.set_dataSource(GetTransac);
                        rgTransactions.clearSelectedItems();
                        rgTransactions.dataBind();
                        rgTransactions_OnGridCreated($find("<%= rgTransactions.ClientID%>"), '');
                        if (rgTransactions.get_selectedItems().length == 0)
                            rgTransactions.selectItem(rgTransactions.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(GetTransac[0].ErrMsg);
                        $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                    }
                }
                else {
                    BindrgTransEmptyGrid();
                    return false;
                }
                if (bucktransAjax == "N") {
                    $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                }
                else {
                    bucktransAjax = "N";
                }
            }

            function GetTransFailure(result) {
                alert(result.get_message());
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").hide("<%=tblPayrollAccumulatorsQuery.ClientID %>");
            }

            function imgTransRefresh_OnClientClick(sender, args) {
                var rgAccumulators = $find("<%= rgAccumulators.ClientID%>").get_masterTableView();
                $find("<%=ralpPayrollAccumulatorsQuery.ClientID %>").show("<%=tblPayrollAccumulatorsQuery.ClientID %>");
                if (rgAccumulators.get_selectedItems().length == 0) {
                    BindrgTransEmptyGrid();
                }
                else {
                    BindrgTrans();
                }
                return false;
            }         
                                                                     
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPayrollAccumulatorsQuery" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblClientPayInfo" width="30%">
                        <tr>
                            <td align="left" style="width: 5%">
                                <asp:ImageButton ID="imgFindGroups" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="22px" Height="22px" ToolTip="Find" OnClientClick="return imgFindGroups_OnClientClick(this);" />
                            </td>
                            <td width="80px" valign="top">
                                <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly="true" MaxLength="10"
                                    onkeydown="PreventBackSpaceTemp(this,event);" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td width="150px" valign="top">
                                <telerik:RadTextBox ID="rtbLegalName" runat="server" ReadOnly="true" MaxLength="10"
                                    onkeydown="PreventBackSpaceTemp(this,event);" Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <uc:ucPayrollGroups ID="PayrollAccumulatorsQuery" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblEmployees" runat="server" style="width: 100%; table-layout: fixed">
                        <tr valign="top">
                            <td>
                                <telerik:RadGrid ID="rgEmployees" runat="server" Width="100%" GridLines="None" AllowFilteringByColumn="true" AllowPaging="true"
                                    AllowSorting="true" PagerStyle-AlwaysVisible="true" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                        <ClientEvents OnGridCreated="rgEmployees_OnGridCreated" OnCommand="rgEmployees_OnCommand"
                                            OnRowSelecting="rgEmployees_OnRowSelecting" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="emp_pay_info_id">
                                        <NoRecordsTemplate>
                                            No Records to Display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblEmployees" runat="server" Text="Employees" />
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkEmpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            Visible="true" OnClientClick="return lnkEmpClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkEmpShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            Visible="true" OnClientClick="return lnkEmpShowHideFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="imgEmpRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgEmpRefresh_OnClientClick(this)"/>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="ssn" FilterControlAltText="Filter ssn column"
                                                FilterControlWidth="70%" HeaderText="SSN" SortExpression="ssn" UniqueName="ssn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="EmpName" FilterControlAltText="Filter EmpName column"
                                                FilterControlWidth="70%" HeaderText="Name" SortExpression="EmpName" UniqueName="EmpName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="employee_status" FilterControlAltText="Filter employee_status column"
                                                FilterControlWidth="70%" HeaderText="Status" SortExpression="employee_status"
                                                UniqueName="employee_status">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="filing_status_type" FilterControlAltText="Filter filing_status_type column"
                                                FilterControlWidth="60%" HeaderText="Filing" SortExpression="filing_status_type"
                                                UniqueName="filing_status_type">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="federal_calc_method" FilterControlAltText="Filter federal_calc_method column"
                                                FilterControlWidth="70%" HeaderText="Federal Calc Method" SortExpression="federal_calc_method"
                                                UniqueName="federal_calc_method">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="state_calc_method" FilterControlAltText="Filter state_calc_method column"
                                                FilterControlWidth="70%" HeaderText="State Calc Method" SortExpression="state_calc_method"
                                                UniqueName="state_calc_method">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="suta_state" FilterControlAltText="Filter suta_state column"
                                                FilterControlWidth="60%" HeaderText="Suta State" SortExpression="suta_state"
                                                UniqueName="suta_state">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="county_name" FilterControlAltText="Filter county_name column"
                                                FilterControlWidth="75%" HeaderText="County Name" SortExpression="county_name"
                                                UniqueName="county_name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="municipality_name" FilterControlAltText="Filter municipality_name column"
                                                FilterControlWidth="70%" HeaderText="Municipality Name" SortExpression="municipality_name"
                                                UniqueName="municipality_name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="school_District_name" FilterControlAltText="Filter school_District_name column"
                                                FilterControlWidth="70%" HeaderText="School District" SortExpression="school_District_name"
                                                UniqueName="school_District_name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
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
                    <table id="tblAcc" runat="server" style="width: 100%; table-layout: fixed">
                        <tr valign="top">
                            <td style="width:50%">
                                <table id="tblAccumulators" runat="server" width="100%" style="table-layout:fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAccumulators" runat="server" Width="100%" AllowFilteringByColumn="true"
                                                AllowSorting="true">
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgAccumulators_OnGridCreated" OnCommand="rgAccumulators_OnCommand"
                                                        OnRowSelecting="rgAccumulators_OnRowSelecting" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1"></Scrolling>
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="emp_pay_info_id,PAY_ACC_ID">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap">
                                                                    <asp:Label ID="lblAccumulators" runat="server" Text="Accumulators" />
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAccClearFilter" runat="server" Text="Clear Filter" Visible="true"
                                                                        OnClientClick="return lnkAccClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAccShowHideFilter" runat="server" Text="Hide Filter" Visible="true"
                                                                        OnClientClick="return lnkAccShowHideFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 20px; white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgAccRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgAccRefresh_OnClientClick(this)"/>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="L_CODE" HeaderText="Code" SortExpression="L_CODE"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter L_CODE column" UniqueName="L_CODE"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ACCUM_FOR" HeaderText="Accum For" SortExpression="ACCUM_FOR"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter ACCUM_FOR column" UniqueName="ACCUM_FOR"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="L_CONTEXT" HeaderText="Context" SortExpression="L_CONTEXT"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter L_CONTEXT column" UniqueName="L_CONTEXT"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td style="width: 50%; ">
                                <table id="tblBuckets" runat="server" style="width: 100%; table-layout: fixed">
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgBuckets" runat="server" Width="100%" GridLines="None" AllowFilteringByColumn="true"
                                                AllowSorting="true">
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgBuckets_onGridCreated" OnCommand="rgBuckets_OnCommand" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    ClientDataKeyNames="emp_pay_info_id,PAY_ACC_ID">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="left" style="white-space: nowrap">
                                                                    <asp:Label ID="lblBuckets" runat="server" Text="Buckets" />
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkBucketsClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkBucketsClearFilter_OnClientClick(this);"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkBucketsShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkBucketsShowHideFilter_OnClientClick(this);"
                                                                        Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 20px; white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgBucketRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgBucketRefresh_OnClientClick(this)"/>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="bucket_year" HeaderText="Year" SortExpression="bucket_year"
                                                            FilterControlWidth="70%" FilterControlAltText="Filter bucket_year column" UniqueName="bucket_year"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bucket_type" HeaderText="Type" SortExpression="bucket_type"
                                                            FilterControlWidth="70%" FilterControlAltText="Filter bucket_type column" UniqueName="bucket_type"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount" HeaderText="Amount" SortExpression="amount"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter amount column" UniqueName="amount"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal" >
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="subject_wages" HeaderText="Sub. wages" SortExpression="subject_wages"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter subject_wages column" UniqueName="subject_wages"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal" >
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="units" HeaderText="Units" SortExpression="units"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter units column" UniqueName="units"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal" >
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="gross_wages" HeaderText="Gross Wages" SortExpression="gross_wages"
                                                            FilterControlWidth="80%" FilterControlAltText="Filter gross_wages column" UniqueName="gross_wages"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal" >
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bucket_number" HeaderText="Num" SortExpression="bucket_number"
                                                            FilterControlWidth="60%" FilterControlAltText="Filter bucket_number column" UniqueName="bucket_number"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataType="System.Int32">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                                                Wrap="false" />
                                                            <ItemStyle Width="70px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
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
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblTransactions" runat="server" style="width: 100%; table-layout: fixed">
                        <tr valign="top">
                            <td>
                                <telerik:RadGrid ID="rgTransactions" runat="server" Width="100%" AllowFilteringByColumn="true"
                                    AllowSorting="true">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgTransactions_OnGridCreated" OnCommand="rgTransactions_OnCommand" OnRowDataBound="rgTransactions_OnRowDataBound"/>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" FrozenColumnsCount="2" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:Label ID="lblTransactions" runat="server" Text="Transactions" />
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkTransClearFilter" runat="server" Text="Clear Filter" 
                                                            OnClientClick="return lnkTransClearFilter_OnClientClick(this);" Visible="true">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkTransShowHideFilter" runat="server" Text="Hide Filter" 
                                                            OnClientClick="return lnkTransShowHideFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="imgTransRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgTransRefresh_OnClientClick(this)"/>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="txn_type" HeaderText="Txn Type" SortExpression="txn_type"
                                                FilterControlWidth="80%" FilterControlAltText="Filter txn_type column" UniqueName="txn_type"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="check_date" DataType="System.DateTime" FilterControlAltText="Filter check_date column"
                                                HeaderText="Check Date" SortExpression="check_date" UniqueName="check_date" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true"
                                                DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="amount" HeaderText="Amount" SortExpression="amount"
                                                FilterControlWidth="75%" FilterControlAltText="Filter amount column" UniqueName="amount"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                                    Wrap="false" />
                                                <ItemStyle Width="90px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="units" HeaderText="Units" SortExpression="units"
                                                FilterControlWidth="70%" FilterControlAltText="Filter units column" UniqueName="units"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="subject_wages" HeaderText="Subject Wages" SortExpression="subject_wages"
                                                FilterControlWidth="80%" FilterControlAltText="Filter subject_wages column" UniqueName="subject_wages"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="gross_wages" HeaderText="Gross Wages" SortExpression="gross_wages"
                                                FilterControlWidth="80%" FilterControlAltText="Filter gross_wages column" UniqueName="gross_wages"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:n2}" DataType="System.Decimal">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="active_flag" FilterControlAltText="Filter active_flag column" AutoPostBackOnFilter="true"
                                                HeaderText="Active?" SortExpression="active_flag" UniqueName="active_flag">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" >
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="comments" HeaderText="Comments" SortExpression="comments"
                                                FilterControlWidth="80%" FilterControlAltText="Filter comments column" UniqueName="comments"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px"
                                                    Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfClientPayInfoID" runat="server" />
                                <asp:HiddenField ID="hfSelEmployee" runat="server" />
                                <asp:HiddenField ID="hfSelAccumulator" runat="server" />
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
