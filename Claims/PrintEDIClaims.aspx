<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintEDIClaims.aspx.vb"
    Inherits="Claims_PrintEDIClaims" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmPrintEDIClaims" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintEDIClaims" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPrintEDIClaims" runat="server">
            <ClientEvents />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPrintEDIClaims">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPrintEDIClaims" LoadingPanelID="ralpPrintEDIClaims" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPrintEDIClaims" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    BindPrintEDIClaims();
                    var rgEDIBatches = $find("<%= rgEDIBatches.ClientID %>");
                    rgEDIBatches.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgEDIBatches.get_element(), "lnkClearFilter").style.display = "none";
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

                function rgEDIBatches_OnGridCreated(sender, args) {

                    browserWinHeight = document.body.clientHeight;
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

                    var otherCtrlHt = 250;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.80;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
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


                // Updated By Surendar.R on 04-03-2017 For Client Side Conversion.

                function ShowPrintedBatches_onclick(sender) {
                    var cbShowPrintedBatches = document.getElementById("cbShowPrintedBatches").checked;
                    if (cbShowPrintedBatches == true) {
                        document.getElementById("<%= hfWhere.ClientID %>").value = "NOT_NULL"
                        var EDIBatches = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView();
                        EDIBatches.rebind();
                    }
                    else {
                        document.getElementById("<%= hfWhere.ClientID %>").value = "NULL"
                    }
                    PageMethods.GetShowPrintBatch(GetShowPrintBatchSuccess, GetShowPrintBatchFailure);
                    function GetShowPrintBatchSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] > 0) {
                                BindPrintEDIClaims();
                            }
                            else {
                                alert("All batches have been printed(cnc)");
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }
                    function GetShowPrintBatchFailure(result) {
                        alert(result.get_message());
                    }
                }

                function rgEDIBatches_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindPrintEDIClaims();
                    }
                }

                function BindPrintEDIClaims() {
                    $find("<%= ralpPrintEDIClaims.ClientID %>").show("<%= tblPrintEDIClaims.ClientID %>");
                    var cbShowPrintedBatches = document.getElementById("cbShowPrintedBatches").checked;
                    if (cbShowPrintedBatches == true) {
                        document.getElementById("<%= hfWhere.ClientID %>").value = "NOT_NULL"
                }
                else {
                    document.getElementById("<%= hfWhere.ClientID %>").value = "NULL"
                    }
                    PageMethods.GetPrintEDIClaims(document.getElementById("<%= hfWhere.ClientID %>").value, $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_pageSize(), $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetPrintEDIClaimsSuccess, GetPrintEDIClaimsFailure);
                    return false;

                }

                function BindEmptyPrintEDIClaims() {
                    var rgEDIBatches = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView();
                    rgEDIBatches.clearSelectedItems();
                    rgEDIBatches.set_virtualItemCount(0);
                    rgEDIBatches.set_dataSource(new Array());
                    rgEDIBatches.dataBind();
                    rgEDIBatches_OnGridCreated($find("<%= rgEDIBatches.ClientID %>"), '');
                }

                function GetPrintEDIClaimsSuccess(result) {
                    var rgEDIBatches = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgEDIBatches.set_virtualItemCount(result[0].RowCount);
                            rgEDIBatches.set_dataSource(result);
                            rgEDIBatches.dataBind();
                            rgEDIBatches_OnGridCreated($find("<%= rgEDIBatches.ClientID %>"), '');
                            rgEDIBatches.selectItem(rgEDIBatches.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPrintEDIClaims();
                    }
                    $find("<%= ralpPrintEDIClaims.ClientID %>").hide("<%= tblPrintEDIClaims.ClientID %>");
                    return false;
                }

                function GetPrintEDIClaimsFailure(result) {
                    $find("<%= ralpPrintEDIClaims.ClientID %>").hide("<%= tblPrintEDIClaims.ClientID %>");
                    alert(result.get_message());
                }

                function lnkShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgEDIBatches.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgEDIBatches.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgEDIBatches_OnGridCreated($find("<%= rgEDIBatches.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgEDIBatches.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgEDIBatches.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearFilterGroups();
                    }
                    BindPrintEDIClaims();
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    ClearFilterGroups();
                    return false;
                }

                function ClearFilterGroups() {
                    var rgEDIBatches = $find("<%= rgEDIBatches.ClientID%>");
                    var filterRow = $telerik.$(rgEDIBatches.get_element()).find(".rgFilterRow");
                    var edi_batch_id = $telerik.findElement(filterRow[0], "edi_batch_id");
                    var edi_source = $telerik.findElement(filterRow[0], "edi_source");
                    var eb_type = $telerik.findElement(filterRow[0], "eb_type");
                    var rcv_date = $telerik.findElement(filterRow[0], "rcv_date");
                    var process_date = $telerik.findElement(filterRow[0], "process_date");
                    var print_date = $telerik.findElement(filterRow[0], "print_date");
                    var manual_cnt = $telerik.findElement(filterRow[0], "manual_cnt");
                    var clm_cnt = $telerik.findElement(filterRow[0], "clm_cnt");

                    rgEDIBatches.get_masterTableView().get_filterExpressions().clear();

                    if (edi_batch_id.value != "" || edi_source.value != "" || eb_type.value != "" || rcv_date.value != "" || process_date.value != "" || print_date.value != "" || manual_cnt.value != "" || clm_cnt.value != "") {
                        BindPrintEDIClaims();
                    }
                    edi_batch_id.value = "";
                    edi_source.value = "";
                    eb_type.value = "";
                    rcv_date.value = "";
                    process_date.value = "";
                    print_date.value = "";
                    manual_cnt.value = "";
                    clm_cnt.value = "";
                }

                function imgRefresh_OnClientClick(sender, args) {
                    BindPrintEDIClaims();
                    return false;
                }

                // Updated By Vignesh Babu.S.S on 10-10-2016 For Report Calling 
                function rbtnPrint_OnClientClicked(sender, args) {
                    if ($find("rgEDIBatches").get_masterTableView().get_selectedItems(0).length > 0) {
                        $find("<%= ralpPrintEDIClaims.ClientID %>").show("<%= tblPrintEDIClaims.ClientID %>");
                        var process_date = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("process_date");
                        var print_date = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("print_date");
                        var eb_type = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("eb_type");
                        var p_query = "all";
                        var paramList = "";
                        if (process_date != null) {

                            if (document.getElementById("<%= rbtInHouse.ClientID %>").checked == true)
                            p_query = "Y";

                        if (document.getElementById("<%= rbtManual.ClientID %>").checked == true)
                            p_query = "N";

                        paramList = "+P_EDI_BATCH_ID=" + document.getElementById("<%= hfBatchID.ClientID %>").value + "+P_QUERY=" + p_query + "+P_CLM_STA_ID=";

                        if (eb_type == "MED") {
                            document.getElementById("<%= hfPrintParameter.ClientID %>").value = 'edi_hcfa_clm';
                            // Added by Sharan M R  on 23-Jun-2020 for Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            var reportName = "EdiHcfaClm";
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                        }
                            
                        else if (eb_type == "DENT") {
                            document.getElementById("<%= hfPrintParameter.ClientID %>").value = 'edi_dent_clm';
                        // Added by Sathish Kumar S  on 02-Jun-2020 for Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                            var reportName = "EdiDentClm";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                        else if (eb_type == "UB92") {
                            document.getElementById("<%= hfPrintParameter.ClientID %>").value = 'edi_ub92_clm';
                        // Added by Sathish Kumar S  on 02-Jun-2020 for Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                            var reportName = "EdiUb92Clm";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(document.getElementById("<%= hfPrintParameter.ClientID %>").value, "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }

                        if (print_date == null) {
                            PageMethods.UpdatePrintEDI(document.getElementById("<%=hfBatchID.ClientID %>").value, UpdatePrintEDISuccess, UpdatePrintEDIFailure);
                            function UpdatePrintEDISuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    $find("<%=rtbUnPrintedCount.ClientID %>").set_value(result.split("|")[1]);
                                    BindPrintEDIClaims();
                                }
                            }
                            function UpdatePrintEDIFailure(result) {
                                alert(result.get_message());
                            }
                        }
                    }
                    else {
                        $find("<%= ralpPrintEDIClaims.ClientID %>").hide("<%= tblPrintEDIClaims.ClientID %>");
                            alert("Claims must be processed before they can be printed");
                            return false;
                        }
                    }
                }

                function selEDIBatches(sender, args) {
                    if ($find("rgEDIBatches").get_masterTableView().get_selectedItems(0).length != 0) {
                        document.getElementById("hfEbType").value = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("eb_type");
                        document.getElementById("hfBatchID").value = $find("<%= rgEDIBatches.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("edi_batch_id"); 
                    }
                }

                // Updated By Vignesh Babu.S.S on 10-10-2016 For Report Calling  -- Start
                function rbtnView_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPrintEDIClaims.ClientID %>").show("<%= tblPrintEDIClaims.ClientID %>");
                        var paramList = "";
                        var reportName = "EdiClmStatistics";
                        rdfparamList = "+p_from_date=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+p_to_date=" + $find("<%= rdpTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+PARAMFORM=NO";
                        paramList = "+p_from_date=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+p_to_date=" + $find("<%= rdpTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        //Added by Anusha S  on 14-Nov-2018 for Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("edi_clm_statistics", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("edi_clm_statistics", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPrintEDIClaimsReport(reportName, paramList, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }


                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPrintEDIClaims.ClientID %>").hide("<%= tblPrintEDIClaims.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPrintEDIClaims.ClientID %>").hide("<%= tblPrintEDIClaims.ClientID %>");
                    alert(retval.get_message());
                }
                // -- End
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblPrintEDIClaims" runat="server" width="100%">
                <tr>
                    <td colspan="3">
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgEDIBatches" GroupPanelPosition="Top" runat="server" AllowSorting="True"
                                        AllowPaging="true" ResolvedRenderMode="Classic" GroupingSettings-CaseSensitive="false"
                                        PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="true">
                                        <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="true"
                                            Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="rgEDIBatches_OnGridCreated" OnCommand="rgEDIBatches_OnCommand"
                                                OnRowSelected="selEDIBatches" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView ClientDataKeyNames="edi_batch_id,eb_type,process_date,print_date"
                                            DataKeyNames="edi_batch_id" AllowMultiColumnSorting="true" AutoGenerateColumns="false"
                                            CommandItemDisplay="Top">
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Batch Number" AutoPostBackOnFilter="True" FilterControlAltText="Filter edi_batch_id column"
                                                    FilterControlWidth="70%" DataField="edi_batch_id" SortExpression="edi_batch_id"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Edi Source" DataField="edi_source" SortExpression="edi_source"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" FilterControlAltText="Filter edi_source column"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="200px" CurrentFilterFunction="StartsWith">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Claim Type" DataField="eb_type" SortExpression="eb_type"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" FilterControlAltText="Filter eb_type column"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn HeaderText="Receive Date" DataField="rcv_date" SortExpression="rcv_date"
                                                    AutoPostBackOnFilter="True" FilterControlAltText="Filter rcv_date column" DataFormatString="{0:MM-dd-yyyy}"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                    ItemStyle-Width="80px" CurrentFilterFunction="EqualTo" FilterDateFormat="MM-dd-yyyy"
                                                    PickerType="None">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn HeaderText="Process Date" DataField="process_date" ItemStyle-HorizontalAlign="Center"
                                                    AutoPostBackOnFilter="True" FilterControlAltText="Filter process_date column"
                                                    SortExpression="process_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-VerticalAlign="Top" DataFormatString="{0:MM-dd-yyyy}" ItemStyle-Wrap="false"
                                                    HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                                    FilterDateFormat="MM-dd-yyyy" PickerType="None">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn HeaderText="Print Date" DataField="print_date" ItemStyle-HorizontalAlign="Center"
                                                    AutoPostBackOnFilter="True" FilterControlAltText="Filter print_date column" SortExpression="print_date"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    DataFormatString="{0:MM-dd-yyyy}" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                    ItemStyle-Width="80px" CurrentFilterFunction="EqualTo" FilterDateFormat="MM-dd-yyyy"
                                                    PickerType="None">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn HeaderText="In house" DataField="clm_cnt" SortExpression="clm_cnt"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" FilterControlAltText="Filter clm_cnt column"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="EqualTo">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Manual Claims" DataField="manual_cnt" SortExpression="manual_cnt"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" FilterControlAltText="Filter manual_cnt column"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="EqualTo">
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
                        <asp:HiddenField ID="hfWhere" runat="server" />
                        <asp:HiddenField ID="hfPrintParameter" runat="server" />
                        <asp:HiddenField ID="hfEbType" runat="server" />
                        <asp:HiddenField ID="hfBatchID" runat="server" />
                        <telerik:RadButton ID="rbtnShowprint" runat="server" Style="display: none">
                        </telerik:RadButton>
                        <asp:Button ID="btnEDIBatchRebind" runat="server" Style="display: none" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <fieldset>
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:CheckBox ID="cbShowPrintedBatches" runat="server" Text="Show printed batches?"
                                                                    AutoPostBack="false" onclick="ShowPrintedBatches_onclick();" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                            <td valign="top">
                                                <fieldset>
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:Label ID="lblUnPrintedCount" runat="server" Text="Unprinted Count">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox runat="server" ID="rtbUnPrintedCount" Width="70px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table> 
                                                </fieldset>
                                            </td>
                                            <td valign="top">
                                                <fieldset>
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:RadioButton ID="rbtAll" runat="server" GroupName="grp1" Text="All" Checked="true"
                                                                    Style="font-family: segoe ui; font-size: 12px; font-weight: bold" />
                                                            </td>
                                                            <td valign="top">
                                                                <asp:RadioButton ID="rbtInHouse" runat="server" GroupName="grp1" Text="In-house"
                                                                    Style="font-family: segoe ui; font-size: 12px; font-weight: bold" />
                                                            </td>
                                                            <td valign="top">
                                                                <asp:RadioButton ID="rbtManual" runat="server" GroupName="grp1" Text="Manual" Style="font-family: segoe ui; font-size: 12px; font-weight: bold" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td valign="top">
                                                                <telerik:RadButton runat="server" ID="rbtnPrint" Text="Print" OnClientClicked="rbtnPrint_OnClientClicked"
                                                                    ToolTip="Enter value for Print" AutoPostBack="false">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="ClaimStatistics" runat="server" Text="Claim Statistics"></asp:Label></legend>
                                                    <table>
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MaxDate="01-01-3000"
                                                                    MinDate="01-01-1800">
                                                                    <DateInput ID="dirdpFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                                                    ErrorMessage="Please enter From Date" ForeColor="Red" ValidationGroup="valDate"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadDatePicker ID="rdpTo" runat="server" Width="100px" MaxDate="01-01-3000"
                                                                    MinDate="01-01-1800">
                                                                    <DateInput ID="dirdpTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblToDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvTo" runat="server" ControlToValidate="rdpTo" ErrorMessage="Please enter To Date"
                                                                    ForeColor="Red" ValidationGroup="valDate" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                <asp:CompareValidator ID="cmpareToDate" runat="server" ControlToCompare="rdpFromDate"
                                                                    ControlToValidate="rdpTo" ForeColor="Red" Operator="GreaterThanEqual" Display="Dynamic"
                                                                    ErrorMessage="To Date on or after <br> the From date." ValidationGroup="valDate"></asp:CompareValidator>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadButton runat="server" ID="rbtnView" AutoPostBack="false" Text="View"
                                                                    TabIndex="3" OnClientClicking="rbtnView_OnClientClicking" ToolTip="Enter value for View"
                                                                    ValidationGroup="valDate">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
