<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollCheckReconNew.aspx.vb"
    Inherits="Account_PayrollCheckReconNew" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmPayChkRecon" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayChkRecon" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayChkRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayChkRecon" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayChkRecon">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayChkRecon" LoadingPanelID="ralpPayChkRecon" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
            <script type="text/javascript">
                var restrictRadWindowOpen = "N";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                // Redirect to welcome screen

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
                    var rgPayChkRegister = $find("<%= rgPayChkRegister.ClientID %>");
                    rgPayChkRegister.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPayChkRegister.get_element(), "lbClearFilter").style.display = "none";
                    BindEmptyPayrollChkRegister();
                }


                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function rgChkReconciliation_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 250;
                    var lnkShowHideFilter = $telerik.findElement($find("<% =rgPayChkRegister.ClientID %>").get_element(), "lnkShowHideFilter")
                    if (browserWinHeight - decideHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgPayChkRegister.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgPayChkRegister.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                            scrollArea.style.height = (browserWinHeight - decideHeight - 34) + "px";
                        }
                        else {
                            scrollArea.style.height = browserWinHeight - decideHeight + "px";
                        }
                        $find("<%= rgPayChkRegister.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgPayChkRegister.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                // For rcbBankAc

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                        var bnk_acc_id = sender.get_value();
                        var desc = args.get_item().get_attributes().getAttribute("Description");
                        var bnk_acc_num = args.get_item().get_attributes().getAttribute("AccNum");
                        $find("<%= rtbDesc.ClientID %>").set_value(desc);
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;

                        if (hfBnkAccId != "" && hfBnkAccId != bnk_acc_id) {
                            $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                            $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");

                            $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                        }
                    }
                }

                function rcbBankAcc_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;

                        if (hfBnkAccId != "") {
                            $find("<%= rtbDesc.ClientID %>").set_value("");
                            document.getElementById("<%= hfBnkAccId.ClientID %>").value = "";

                            $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                            $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");

                            $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                        }
                    }
                }

                function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                    var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    $find("<%= rtbDesc.ClientID %>").set_value(desc);
                    var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                    rcbBankAcc.set_text(bnk_acc_code);

                    if (hfBnkAccId != "" && hfBnkAccId != bnk_acc_id) {
                        $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                        $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                        $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                        $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");
                        $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                    }
                }

                function ibSearchBnkAcc_OnClientClick(sender) {
                    if (restrictRadWindowOpen == "N")
                        ucSearchBank("ba.reconciliation_flag='Y'");
                    else
                        restrictRadWindowOpen = "N";
                    return false;
                }

                // ------ rbGetChecks Click(Calling Bind rgPayChkRegister(BindPayrollChkRegister)) -----//

                function rbGetChecks_OnClientClicked(sender, args) {
                    if (args.get_domEvent().keyCode == 13) {
                        restrictRadWindowOpen = "Y";
                    }
                    if (document.getElementById("<%=hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                    }
                    else {
                        BindPayrollChkRegister();
                    }
                    return false;
                }

                //----------------------Bind rgPayChkRegister------------------------------------------//

                function BindPayrollChkRegister() {
                    var masterTableView = $find("<%= rgPayChkRegister.ClientID %>").get_masterTableView();
                    $find('<%= ralpPayChkRecon.ClientID %>').show('<%= tblPayChkRecon.ClientID %>');

                    var p_bnk_acc_id = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    var rdpQryCheckDate = $find("<%= rdpQryCheckDate.ClientID %>").get_selectedDate();
                    var rntbQryStrtChkNo = $find("<%= rntbQryStrtChkNo.ClientID %>").get_value();
                    var rntbQryEndChkNo = $find("<%= rntbQryEndChkNo.ClientID %>").get_value();

                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value != "" && rdpQryCheckDate != "" && rntbQryStrtChkNo >= "0" && rntbQryEndChkNo != "") {
                        PageMethods.GetPayChkRegister(document.getElementById("<%= hfBnkAccId.ClientID %>").value, new Date($find("<%= rdpQryCheckDate.ClientID %>").get_selectedDate()).format("dd-MMM-yyyy"), $find("<%= rntbQryStrtChkNo.ClientID %>").get_value(), $find("<%= rntbQryEndChkNo.ClientID %>").get_value(), "", masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPayChkRegisterSuccess, GetPayChkRegisterFailure);
                    }
                    else {
                        BindEmptyPayrollChkRegister();
                    }
                    return false;
                }

                function GetPayChkRegisterSuccess(Result) {
                    var rgPayChkRegister = $find("<%= rgPayChkRegister.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPayChkRegister.set_virtualItemCount(Result[0].ChkReconCnt);
                            rgPayChkRegister.clearSelectedItems();
                            rgPayChkRegister.set_dataSource(Result);
                            rgPayChkRegister.dataBind();
                            rgChkReconciliation_OnGridCreated($find("<%= rgPayChkRegister.ClientID%>"), '');
                            if (rgPayChkRegister.get_selectedItems().length == 0) {
                                rgPayChkRegister.selectItem(rgPayChkRegister.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayrollChkRegister();
                    }
                    $find('<%= ralpPayChkRecon.ClientID %>').hide('<%= tblPayChkRecon.ClientID %>');
                    return false;
                }

                function GetPayChkRegisterFailure(Result) {
                    $find('<%= ralpPayChkRecon.ClientID %>').hide('<%= tblPayChkRecon.ClientID %>');
                    alert(Result.get_message());
                    return false;
                }

                function BindEmptyPayrollChkRegister() {
                    var rgPayChkRegister = $find("<%= rgPayChkRegister.ClientID%>").get_masterTableView();
                    rgPayChkRegister.clearSelectedItems();
                    rgPayChkRegister.set_virtualItemCount(0);
                    rgPayChkRegister.set_dataSource(new Array());
                    rgPayChkRegister.dataBind();
                    rgChkReconciliation_OnGridCreated($find("<%= rgPayChkRegister.ClientID %>"), '');
                    $find('<%= ralpPayChkRecon.ClientID %>').hide('<%= tblPayChkRecon.ClientID %>');
                    return false;
                }

                function rgPayChkRegister_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindPayrollChkRegister();
                    }
                    return false;
                }

                function lnkGetRecord_OnClientClicking(sender, args) {
                    BindPayrollChkRegister();
                    return false;
                }

                function rgPayChkRegister_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        event.preventDefault();
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();
                        setTimeout(function () { $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "lnkGetRecord").click(); }, 200);
                    }
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPayChkRegister.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "lbClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgPayChkRegister.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "lbClearFilter").style.display = "none";
                        clearFilterPayChkRegister();
                    }
                    rgChkReconciliation_OnGridCreated($find("<%= rgPayChkRegister.ClientID %>"), '');
                    return false;
                }


                function ibRefreshButton_OnClientClick(sender) {
                    if ($find("<%= rgPayChkRegister.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindPayrollChkRegister();
                    }
                    else {
                        BindEmptyPayrollChkRegister();
                    }
                    return false;
                }

                function lbClearFilter_OnClientClick(sender) {
                    clearFilterPayChkRegister();
                    return false;
                }


                function clearFilterPayChkRegister() {
                    var rgPayChkRegister = $find("<%= rgPayChkRegister.ClientID %>");
                    var filterRow = $telerik.$(rgPayChkRegister.get_element()).find(".rgFilterRow");
                    rgPayChkRegister.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findControl(filterRow[0], "ChkDate").clear();
                    $telerik.findControl(filterRow[0], "RecDate").clear();
                    $telerik.findElement(filterRow[0], "ChkNumber").value = "";
                    $telerik.findElement(filterRow[0], "ChkAmt").value = "";
                    $telerik.findElement(filterRow[0], "Name").value = "";
                    $telerik.findElement(filterRow[0], "SSN").value = "";
                    BindPayrollChkRegister();
                    return false;
                }

                //===========PDF,Excel OnClick Event(Calling wsBackStage.GetReportFileName)===========//

                function rbPdf_OnClientClicking(sender, args) {
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";

                    var p_excel_flag;
                    var reportFormat;
                    var reportName;
                    if (sender.get_id().toString().indexOf("rbPdf") != -1) {
                        p_excel_flag = "N";
                        reportFormat = "PDF";
                        reportName = "pay_check_reconciliation";
                        trdxFormat = "pdf"
                        trdxName = "PayCheckReconciliation";
                        
                    }
                    else {
                        if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                            alert("Bank account must be selected before continuing");
                            return false;
                        }
                        if (Page_ClientValidate("vgPrint") == false) {
                            return false;
                        }
                        p_excel_flag = "Y";
                        reportFormat = "DELIMITEDDATA_ONLY";
                        reportName = "pay_check_recon_xls";
                        trdxFormat = "xlsx";
                        trdxName = "PayCheckReconXls";

                    }

                    $find("<%= ralpPayChkRecon.ClientID %>").show("<%= tblPayChkRecon.ClientID %>");
                    var p_bnk_acc_id = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    var p_start_date;
                    if ($find("<%= rdpDateFrom.ClientID %>").get_selectedDate() == null)
                        p_start_date = "";
                    else
                        p_start_date = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_end_date;
                    if ($find("<%= rdpDateTo.ClientID %>").get_selectedDate() == null)
                        p_end_date = "";
                    else
                        p_end_date = $find("<%= rdpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_recon_type = $find("<%= rcbReconType.ClientID %>").get_value();
                    var p_as_of_flag;
                    //Changed hfBnkAccId to cbAsOf
                    if (document.getElementById("<%= cbAsOf.ClientID %>").checked)
                        p_as_of_flag = "Y";
                    else
                        p_as_of_flag = "N";

                    var rdfParam = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_START_DATE=" + p_start_date + "+P_END_DATE=" + p_end_date + "+P_RECONCILE_TYPE=" + p_recon_type + "+P_EXCEL_FLAG=" + p_excel_flag + "+P_AS_OF_FLAG=" + p_as_of_flag + "+DELIMITED_HDR=YES";
                    var trdxParam = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_START_DATE=" + p_start_date + "+P_END_DATE=" + p_end_date + "+P_RECONCILE_TYPE=" + p_recon_type + "+P_EXCEL_FLAG=" + p_excel_flag + "+P_AS_OF_FLAG=" + p_as_of_flag;
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollCheckReconReport(trdxParam, trdxName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName(reportName, reportFormat, rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName(reportName, reportFormat, rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPayrollCheckReconReport(trdxParam, trdxName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }


                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    alert(result.get_message());
                }

                //-----------------------Clear Check Click(Calling rbClearCheck_Click)----------------------//

                function rbClearCheck_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                        args.set_cancel(true);
                        return false;
                    }
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";
                    if ($find("<%= rgPayChkRegister.ClientID %>").get_masterTableView().get_dataItems().length > 0) {

                        var rdpStatementDate = $find("<%= rdpStatementDate.ClientID %>").get_selectedDate();
                        var rntbStrtChkNo = $find("<%= rntbStrtChkNo.ClientID %>").get_value();
                        var rntbEndChkNo = $find("<%= rntbEndChkNo.ClientID %>").get_value();

                        if (rdpStatementDate != "" && rntbStrtChkNo >= "0" && rntbEndChkNo != "") {
                            var masterTableView = $find("<%= rgPayChkRegister.ClientID %>").get_masterTableView();
                            $find('<%= ralpPayChkRecon.ClientID %>').show('<%= tblPayChkRecon.ClientID %>');
                            PageMethods.rbClearCheck_Click(document.getElementById("<%= hfBnkAccId.ClientID %>").value, new Date($find("<%= rdpStatementDate.ClientID %>").get_selectedDate()).format("dd-MMM-yyyy"), $find("<%= rntbStrtChkNo.ClientID %>").get_value(), $find("<%= rntbEndChkNo.ClientID %>").get_value(), BindRbClearCheckSuccess, BindRbClearCheckFailure);
                        }
                    }
                    return false;
                }

                function BindRbClearCheckSuccess(result) {
                    var masterTableView = $find("<%= rgPayChkRegister.ClientID %>").get_masterTableView();
                    if (result.split("|")[0] == "SUCCESS") {
                        PageMethods.GetPayChkRegister(document.getElementById("<%= hfBnkAccId.ClientID %>").value, new Date($find("<%= rdpQryCheckDate.ClientID %>").get_selectedDate()).format("dd-MMM-yyyy"), $find("<%= rntbQryStrtChkNo.ClientID %>").get_value(), $find("<%= rntbQryEndChkNo.ClientID %>").get_value(), result.split("|")[1], masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPayChkRegisterSuccess, GetPayChkRegisterFailure);
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    return false;
                }

                function BindRbClearCheckFailure(result) {
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                //------------------------------- UnCheck Click(Calling rbUnClearCheck_Click)---------------//

                function rbUnClearCheck_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                        args.set_cancel(true);
                        return false;
                    }
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";
                    if ($find("<%= rgPayChkRegister.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var rdpStatementDate = $find("<%= rdpStatementDate.ClientID %>").get_selectedDate();
                        var rntbStrtChkNo = $find("<%= rntbStrtChkNo.ClientID %>").get_value();
                        var rntbEndChkNo = $find("<%= rntbEndChkNo.ClientID %>").get_value();
                        if (rdpStatementDate != "" && rntbStrtChkNo != "" && rntbEndChkNo != "") {
                            PageMethods.rbUnClearCheck_Click(document.getElementById("<%= hfBnkAccId.ClientID %>").value, new Date($find("<%= rdpStatementDate.ClientID %>").get_selectedDate()).format("dd-MMM-yyyy"), $find("<%= rntbStrtChkNo.ClientID %>").get_value(), $find("<%= rntbEndChkNo.ClientID %>").get_value(), BindRbUnClearCheckSuccess, BindRbUnClearCheckFailure);
                        }
                    }
                    return false;
                }


                function BindRbUnClearCheckSuccess(result) {
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    if (result == "SUCCESS") {
                        BindPayrollChkRegister();
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }

                function BindRbUnClearCheckFailure(result) {
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                //----------------------------------To Import File OnClick()---------------------------------------//

                function rbImport_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                        args.set_cancel(true);
                    }
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";
                }

                //----------------------------------To validateRadUpload File---------------------------------------//

                function validateRadUpload(source, e) {
                    e.IsValid = false;
                    var ruDownload = source.id.split("cvDownload")[0] + "ruDownload";
                    var upload = $find(ruDownload);
                    e.IsValid = upload.getUploadedFiles().length != 0;
                }

                //---------------------------Choose Reconciliation Type Combo box To Get PDF,Excel------------------//

                function rcbReconType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                //----------------------getcity data-----------//

                function GetCityData() {
                    $find("<%= ralpPayChkRecon.ClientID %>").show("<%= tblPayChkRecon.ClientID %>");
                    PageMethods.getCityData(document.getElementById("<%= hfBnkAccId.ClientID %>").value, document.getElementById("<%= hfFileName.ClientID %>").value, GetcitydataSuccess, GetcitydataFailure);
                    return false;
                }

                function GetcitydataSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindPayrollChkRegister();
                        alert(result.split("|")[0]);
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    return false;
                }

                function GetcitydataFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function cbAsOf_onkeydown(sender, args) {
                    return false;
                }

                // To restrict using enter key
                function rdpDateFrom_OnKeyPress(sender, args) {
                    if (args.get_domEvent() != null) {
                        // when the keybord event is Enter key event             
                        if (args._keyCode == 13) {
                            args.set_cancel(true);
                        }
                    }
                }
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
        <table id="tblPayChkRecon" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Bank" Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                                <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                            </td>
                            <td>
                            </td>
                            <td valign="middle" style="width: 124px;">
                                <asp:Label ID="lblBnkAcc" runat="server" Width="100px" Text="Bank Code"></asp:Label>
                            </td>
                            <td valign="top" style="width: 135px;">
                                <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                            </td>
                            <td>
                            </td>
                            <td valign="top" style="width: 200px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" Width="230px" Enabled="false">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                            </td>
                            <td valign="top">
                                <telerik:RadAsyncUpload ID="ruDownload" runat="server" MaxFileInputsCount="1" Height="15px"
                                    Width="240px" Style="vertical-align: middle;">
                                </telerik:RadAsyncUpload>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbImport" Text="Import" runat="server" TabIndex="3" Width="70px"
                                    OnClientClicking="rbImport_OnClientClicking" AutoPostBack="true" ValidationGroup="vgDownload">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr valign="top">
                            <td colspan="6">
                            </td>
                            <td colspan="2">
                                <asp:CustomValidator ID="cvDownload" runat="server" ClientValidationFunction="validateRadUpload"
                                    ErrorMessage="Please select a file" ValidationGroup="vgDownload" Style="font-size: small"
                                    Display="Dynamic" ValidateEmptyText="true" ForeColor="Red">
                                </asp:CustomValidator>
                            </td>
                            <td colspan="4">
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr valign="top">
                            <td colspan="1" style="width: 23px">
                            </td>
                            <td valign="middle" style="width: 123px;">
                                <asp:Label ID="lblReconType" runat="server" Width="120px" Text="Reconciliation Type"></asp:Label>
                            </td>
                            <td valign="top" style="width: 140px;">
                                <telerik:RadComboBox ID="rcbReconType" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                    ValidationGroup="vgReconReport" HighlightTemplatedItems="true" Filter="StartsWith"
                                    TabIndex="4" OnClientKeyPressing="rcbReconType_OnClientKeyPressing" Width="130px">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CLEARED" Value="CLEARED" />
                                        <telerik:RadComboBoxItem runat="server" Text="OUTSTANDING" Value="OUTSTANDING" />
                                        <telerik:RadComboBoxItem runat="server" Text="VOID" Value="VOID" />
                                        <telerik:RadComboBoxItem runat="server" Text="ALL TYPES" Value="ALLTYPES" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="middle" style="width: 107px">
                                <asp:Label ID="lblDateFrom" runat="server" Width="107px" Text="Date From"></asp:Label>
                            </td>
                            <td valign="top" style="width: 125px;">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px">
                                    <DateInput ID="diDateFrom" runat="server" TabIndex="5" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="middle" style="width: 10px;">
                                <asp:Label ID="lblDateTo" runat="server" Width="110px" Text="To"></asp:Label>
                            </td>
                            <td valign="top" style="width: 130px;">
                                <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="100px">
                                    <DateInput ID="diDateTo" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" style="width: 78px;">
                                <asp:CheckBox ID="cbAsOf" runat="server" Width="65px" TabIndex="7" Text="As Of?"
                                    onkeydown="cbAsOf_onkeydown(this,event);" />
                            </td>
                            <td valign="top" style="width: 79px;">
                                <telerik:RadButton ID="rbPdf" Text="PDF" TabIndex="8" runat="server" Width="70px"
                                    OnClientClicking="rbPdf_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbExcel" Text="Excel" TabIndex="9" runat="server" Width="70px"
                                    OnClientClicking="rbPdf_OnClientClicking" ValidationGroup="vgPrint" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                    Display="Dynamic" ValidationGroup="vgPrint" ForeColor="Red" ErrorMessage="Please enter From Date"></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpDateTo"
                                    Display="Dynamic" ValidationGroup="vgPrint" ForeColor="Red" ErrorMessage="Please enter To Date"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDateTo" runat="server" ControlToValidate="rdpDateTo"
                                    Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgPrint"
                                    ControlToCompare="rdpDateFrom" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                            </td>
                            <td colspan="4">
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td colspan="1" style="width: 23px" valign="top">
                            </td>
                            <td valign="middle" style="width: 88px;">
                                <asp:Label ID="lblQryCheckDate" Width="125px" runat="server" Text="Check Date"></asp:Label>
                            </td>
                            <td valign="top" style="width: 140px;">
                                <telerik:RadDatePicker ID="rdpQryCheckDate" runat="server" Width="100px">
                                    <DateInput ID="diReconDate" runat="server" TabIndex="10" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="middle" style="width: 107px">
                                <asp:Label ID="lblQryStartChkNo" runat="server" Text="Starting Check No."></asp:Label>
                            </td>
                            <td valign="top" style="width: 124px;">
                                <telerik:RadNumericTextBox ID="rntbQryStrtChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="11" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="middle" style="white-space: nowrap; width: 110px;">
                                <asp:Label ID="lblQryEndChkNo" runat="server" Text="Ending Check No." Width="90px"></asp:Label>
                            </td>
                            <td valign="top" style="width: 127px;">
                                <telerik:RadNumericTextBox ID="rntbQryEndChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="12" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top" colspan="4" style="width: 100px">
                                <telerik:RadButton ID="rbGetChecks" Text="Get Checks" runat="server" Width="70px"
                                    AutoPostBack="false" ValidationGroup="vgGetChecks" TabIndex="13" OnClientClicked="rbGetChecks_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" valign="top">
                            </td>
                            <td valign="top">
                                <asp:RequiredFieldValidator ID="rfvQryCheckDate" runat="server" ControlToValidate="rdpQryCheckDate"
                                    Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter Check Date"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                            </td>
                            <td valign="top" colspan="2">
                                <asp:RequiredFieldValidator ID="rfvQryStrtChkNo" runat="server" ControlToValidate="rntbQryStrtChkNo"
                                    Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter Start Check No."></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" colspan="2">
                                <asp:RequiredFieldValidator ID="rfvQryEndChkNo" runat="server" ControlToValidate="rntbQryEndChkNo"
                                    Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter End Check No."></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvQryEndChkNo" runat="server" ControlToValidate="rntbQryEndChkNo"
                                    Type="Double" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgGetChecks"
                                    ControlToCompare="rntbQryStrtChkNo" ErrorMessage="Check End number must be greater than <br>or equal to Start check number"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgPayChkRegister" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                                    AutoGenerateColumns="false" AllowFilteringByColumn="true" Width="950px" AllowPaging="true"
                                    PageSize="100" ResolvedRenderMode="Classic" OnKeyDown="return rgPayChkRegister_OnKeyDown(event);"
                                    PagerStyle-Font-Bold="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgChkReconciliation_OnGridCreated" OnCommand="rgPayChkRegister_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView DataKeyNames="PayChkRegID" ClientDataKeyNames="PayChkRegID,ChkDate,ChkNumber,ChkAmt,RecDate,Name,SSN"
                                        TableLayout="Fixed" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <NoRecordsTemplate>
                                            No records to display.
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Checks (F8)" CommandName="Rebind"
                                                            OnClientClick="return lnkGetRecord_OnClientClicking(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="width: 70px" align="right">
                                                        <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lbClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 65px" align="right">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px" align="right">
                                                        <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                            OnClientClick="return ibRefreshButton_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridDateTimeColumn DataField="ChkDate" FilterControlAltText="Filter ChkDate column"
                                                FilterDateFormat="MM-dd-yyyy" HeaderText="Check Date " SortExpression="ChkDate"
                                                UniqueName="ChkDate" AutoPostBackOnFilter="true" FilterControlWidth="75px" CurrentFilterFunction="EqualTo"
                                                PickerType="None" DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime"
                                                AndCurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="108px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="ChkNumber" FilterControlAltText="Filter ChkNumber column"
                                                HeaderText="Check Number" SortExpression="ChkNumber" UniqueName="ChkNumber" FilterControlWidth="90px"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="127px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ChkAmt" FilterControlAltText="Filter ChkAmt column"
                                                DataFormatString="{0:N}" AutoPostBackOnFilter="true" HeaderText="Check Amount"
                                                ReadOnly="True" SortExpression="ChkAmt" FilterControlWidth="80px" UniqueName="ChkAmt"
                                                CurrentFilterFunction="EqualTo" AllowFiltering="true" DataType="System.Decimal">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="132px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="RecDate" FilterControlAltText="Filter RecDate column"
                                                FilterDateFormat="MM-dd-yyyy" HeaderText="Cleared Date " SortExpression="RecDate"
                                                UniqueName="RecDate" AutoPostBackOnFilter="true" FilterControlWidth="80px" CurrentFilterFunction="EqualTo"
                                                PickerType="None" DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime"
                                                AndCurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="123px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="280px" HeaderText="Recipient Name"
                                                SortExpression="Name" UniqueName="Name" CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="320px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="SSN" FilterControlAltText="Filter SSN column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="65px" HeaderText="Recipient SSN"
                                                SortExpression="SSN" UniqueName="SSN" CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="122px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table runat="server">
                        <tr>
                            <td colspan="1" style="width: 23px">
                            </td>
                            <td style="width: 90px">
                                <asp:Label ID="lblStmtDate" runat="server" Text="Statement Date"></asp:Label>
                            </td>
                            <td style="width: 103px">
                                <telerik:RadDatePicker ID="rdpStatementDate" runat="server" Width="100px">
                                    <DateInput ID="diStatementDate" runat="server" TabIndex="14" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td style="width: 108px">
                                <asp:Label ID="lblStrtChkNo" runat="server" Text="Starting Check No."></asp:Label>
                            </td>
                            <td style="width: 110px">
                                <telerik:RadNumericTextBox ID="rntbStrtChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="15" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td style="width: 100px">
                                <asp:Label ID="lblEndChkNo" runat="server" Text="Ending Check No."></asp:Label>
                            </td>
                            <td style="width: 115px">
                                <telerik:RadNumericTextBox ID="rntbEndChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="16" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td colspan="4">
                                <telerik:RadButton ID="rbClearCheck" Text="Clear Check" runat="server" Width="90px"
                                    AutoPostBack="false" ValidationGroup="vgClearCheck" OnClientClicking="rbClearCheck_OnClientClicking"
                                    TabIndex="17">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbUnClearCheck" Text="Unclear Check" runat="server" Width="90px"
                                    AutoPostBack="false" ValidationGroup="vgClearCheck" OnClientClicking="rbUnClearCheck_OnClientClicking"
                                    TabIndex="18">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvStatementDate" runat="server" ControlToValidate="rdpStatementDate"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter Statement Date"></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvStrtChkNo" runat="server" ControlToValidate="rntbStrtChkNo"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter Start Check No."></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvEndChkNo" runat="server" ControlToValidate="rntbEndChkNo"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter End Check No."></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvEndChkNo" runat="server" ControlToValidate="rntbEndChkNo"
                                    Type="Double" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgClearCheck"
                                    ControlToCompare="rntbStrtChkNo" ErrorMessage="Check End number must be greater than <br>or equal to Start check number"></asp:CompareValidator>
                            </td>
                            <td colspan="4">
                                <asp:HiddenField ID="hfFileName" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfBnkAccId" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
