<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreatePaymtTemplate.aspx.vb"
    Inherits="MailRoom_CreatePaymtTemplate" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 11px;
        }
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 2px;
            padding-bottom: 2px;
        }
    </style>
</head>
<body>
    <form id="frmPaymtTemplate" runat="server">
    <telerik:RadScriptManager ID="rsmPaymtTemplate" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPaymtTemplate" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPaymtTemplate" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPaymtTemplate">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPaymtTemplate" LoadingPanelID="ralpPaymtTemplate" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPaymtTemplate" runat="server">
        <script type="text/javascript" language="javascript">
            var PaymntBatchMode = "";
            var PaymntCriteriaMode = "";
            var clearFilter = "NO";
            var alertFlag = "YES";

            function pageLoad() {
                $find("<%=rgPaymtTemp.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgPaymtTemp.ClientID %>").get_element(), "lnkPaymtTempClrFltr").style.display = "none";

                $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgPayBatchCriteria.ClientID %>").get_element(), "lnkPaymtTempDtlClrFltr").style.display = "none";
                BindPaymtTemp();
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

            function rcbComboBox_OnClientItemsRequested(sender, args) {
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                        sender.commitChanges();
                    }
                }
            }

            // -------------------------- Payment Batch Template Starts ---------------------------- //

            function rgPaymtTemp_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    browserWinHeight = document.documentElement.clientHeight;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    browserWinHeight = document.body.clientHeight;
                }
                if ($telerik.findElement($find("<%= rgPaymtTemp.ClientID%>").get_element(), "lnkPaymtTempShwFltr").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight * 0.21;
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
            }

            function rgPaymtTemp_OnCommand(sender, args) {
                args.set_cancel(true);
                if (clearFilter == "NO") {
                    if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        $find("<%= rgPaymtTemp.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindPaymtTemp();
                    }
                }
                if (args.get_commandName() == "Edit") {
                    PaymntBatchMode = "UPDATE";
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    document.getElementById("<%= hfPaymtTempID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_tmp_id");

                    var template = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_tmp_code");
                    if (template != null) {
                        $find("<%= rtbTemplate.ClientID %>").set_value(template);
                    }
                    else {
                        $find("<%= rtbTemplate.ClientID %>").set_value("");
                    }

                    var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                    if (description != null) {
                        $find("<%= rtbDesc.ClientID %>").set_value(description);
                    }
                    else {
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                    }

                    $find("<%= rntbSeq.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_sequence"));

                    var monFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_mon_flag");
                    if (monFlag == "Y") {
                        document.getElementById("<%= cbAutoRunMon.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAutoRunMon.ClientID %>").checked = false;
                    }

                    var tueFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_tue_flag");
                    if (tueFlag == "Y") {
                        document.getElementById("<%= cbAutoRunTue.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAutoRunTue.ClientID %>").checked = false;
                    }

                    var wedFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_wed_flag");
                    if (wedFlag == "Y") {
                        document.getElementById("<%= cbAutoRunWed.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAutoRunWed.ClientID %>").checked = false;
                    }

                    var thuFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_thu_flag");
                    if (thuFlag == "Y") {
                        document.getElementById("<%= cbAutoRunThu.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAutoRunThu.ClientID %>").checked = false;
                    }

                    var friFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("auto_run_fri_flag");
                    if (friFlag == "Y") {
                        document.getElementById("<%= cbAutoRunFri.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAutoRunFri.ClientID %>").checked = false;
                    }

                    var sendEmailFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("send_email_flag");
                    if (sendEmailFlag == "Y") {
                        document.getElementById("<%= cbSndEmail.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbSndEmail.ClientID %>").checked = false;
                    }

                    var recipientType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("recipient_type");
                    var printMethod = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("print_method");
                    var batchType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_typ_id");
                    $find("<%= rcbReceipType.ClientID %>").set_text(recipientType);
                    $find("<%= rcbReceipType.ClientID %>").set_value(recipientType);
                    $find("<%= rcbPrintMethod.ClientID %>").set_text(printMethod);
                    $find("<%= rcbPrintMethod.ClientID %>").set_value(printMethod);
                    $find("<%= rcbPayBatType.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_typ_code"));
                    $find("<%= rcbPayBatType.ClientID %>").set_value(batchType);

                    $find("<%= rwPaymntTemp.ClientID %>").set_title("Edit Payment Batch Template");
                    $find("<%= rwPaymntTemp.ClientID %>").show();
                    $find("<%= rtbTemplate.ClientID %>").focus();
                }
                if (args.get_commandName() == "Delete") {
                    PaymntBatchMode = "DELETE";
                    var pay_bat_tmp_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_tmp_code");
                    if (pay_bat_tmp_code != null) {
                        if (confirm("Are you sure you want to delete the Template - " + pay_bat_tmp_code + "?")) {
                            PageMethods.GetPaymntBatch(PaymntBatchMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_tmp_id"), "", ""
                                                    , "", "", "", "", "", "", "", "", "", "", GetPaymntBatchSuccess, GetPaymntBatchFailure);
                        }
                    }
                    else {
                        if (confirm("Are you sure you want to delete the Template ?")) {
                            PageMethods.GetPaymntBatch(PaymntBatchMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_tmp_id"), "", ""
                                                    , "", "", "", "", "", "", "", "", "", "", GetPaymntBatchSuccess, GetPaymntBatchFailure);
                        }
                    }
                }
            }

            function lnkPaymtTempShwFltr_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgPaymtTemp.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%=rgPaymtTemp.ClientID %>").get_element(), "lnkPaymtTempClrFltr").style.display = "";
                    rgPaymtTemp_OnGridCreated($find("<%= rgPaymtTemp.ClientID %>"), '');
                }
                else {
                    $find("<%=rgPaymtTemp.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgPaymtTemp.ClientID%>").get_element(), "lnkPaymtTempClrFltr").style.display = "none";
                    ClearFilterPaymtTemp();
                    rgPaymtTemp_OnGridCreated($find("<%= rgPaymtTemp.ClientID %>"), '');
                }
                return false;
            }

            function lnkPaymtTempClrFltr_OnClientClick(sender, args) {
                ClearFilterPaymtTemp();
                return false;
            }

            function ClearFilterPaymtTemp() {
                var rgPaymtTemp = $find("<%= rgPaymtTemp.ClientID %>");
                var filterRow = $telerik.$(rgPaymtTemp.get_element()).find(".rgFilterRow");
                var pay_bat_tmp_code = $telerik.findElement(filterRow[0], "pay_bat_tmp_code");
                var description = $telerik.findElement(filterRow[0], "description");
                var auto_run_sequence = $telerik.findElement(filterRow[0], "auto_run_sequence");
                var pay_bat_typ_code = $telerik.findElement(filterRow[0], "pay_bat_typ_code");

                var rcbAutoRunMonFlg = $telerik.findControl(filterRow[0], "rcbAutoRunMonFlg");
                if (rcbAutoRunMonFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunMonFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbAutoRunTueFlg = $telerik.findControl(filterRow[0], "rcbAutoRunTueFlg");
                if (rcbAutoRunTueFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunTueFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbAutoRunMonFlg = $telerik.findControl(filterRow[0], "rcbAutoRunMonFlg");
                if (rcbAutoRunMonFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunMonFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbAutoRunWedFlg = $telerik.findControl(filterRow[0], "rcbAutoRunWedFlg");
                if (rcbAutoRunWedFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunWedFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbAutoRunThuFlg = $telerik.findControl(filterRow[0], "rcbAutoRunThuFlg");
                if (rcbAutoRunThuFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunThuFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbAutoRunFriFlg = $telerik.findControl(filterRow[0], "rcbAutoRunFriFlg");
                if (rcbAutoRunFriFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbAutoRunFriFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbSndEmailFlg = $telerik.findControl(filterRow[0], "rcbSndEmailFlg");
                if (rcbSndEmailFlg.get_value() != "All") {
                    clearFilter = "YES";
                    rcbSndEmailFlg.findItemByText("All").select();
                    clearFilter = "NO"
                }
                var rcbFltrRecptType = $telerik.findControl(filterRow[0], "rcbFltrRecptType");
                if (rcbFltrRecptType.get_value() != "ALL") {
                    clearFilter = "YES";
                    rcbFltrRecptType.findItemByText("All").select();
                    clearFilter = "NO";
                }
                var rcbFltrPrntMthd = $telerik.findControl(filterRow[0], "rcbFltrPrntMthd");
                if (rcbFltrPrntMthd.get_value() != "All") {
                    clearFilter = "YES";
                    rcbFltrPrntMthd.findItemByText("All").select();
                    clearFilter = "NO";
                }

                rgPaymtTemp.get_masterTableView().get_filterExpressions().clear();
                pay_bat_tmp_code.value = "";
                description.value = "";
                auto_run_sequence.value = "";
                pay_bat_typ_code.value = "";
                BindPaymtTemp();
            }

            function imgPaymtTempRefresh_OnClientClick(sender, args) {
                BindPaymtTemp();
                return false;
            }

            function BindEmptyPaymtTempGrid() {
                var rgPaymtTemp = $find("<%= rgPaymtTemp.ClientID %>").get_masterTableView();
                rgPaymtTemp.clearSelectedItems();
                rgPaymtTemp.set_virtualItemCount(0);
                rgPaymtTemp.set_dataSource(new Array());
                rgPaymtTemp.dataBind();
                rgPaymtTemp_OnGridCreated($find("<%= rgPaymtTemp.ClientID %>"), '');
            }

            function BindPaymtTemp() {
                var rgPaymtTemp = $find("<%= rgPaymtTemp.ClientID %>").get_masterTableView();
                var cbInActive = document.getElementById("<%= cbInActive.ClientID %>");
                if (rgPaymtTemp != null) {
                    $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                    if (cbInActive.checked == true) {
                        cbInActive = "Y";
                    }
                    else {
                        cbInActive = "N";
                    }
                    PageMethods.GetPaymtTemp(rgPaymtTemp.get_currentPageIndex(), rgPaymtTemp.get_pageSize(), rgPaymtTemp.get_sortExpressions().toString(),
                                             rgPaymtTemp.get_filterExpressions().toList(), cbInActive, GetPaymtTempSuccess, GetPaymtTempFailure);
                }
            }

            function GetPaymtTempSuccess(result) {
                var rgPaymtTemp = $find("<%= rgPaymtTemp.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPaymtTemp.set_virtualItemCount(result[0].PaymtTempCount);
                        rgPaymtTemp.set_dataSource(result);
                        rgPaymtTemp.clearSelectedItems();
                        rgPaymtTemp.dataBind();
                        rgPaymtTemp_OnGridCreated($find("<%= rgPaymtTemp.ClientID %>"), '');
                        if (rgPaymtTemp.get_selectedItems().length == 0)
                            rgPaymtTemp.selectItem(rgPaymtTemp.get_dataItems()[0].get_element());
                    }
                    else {
                        $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyPaymtTempGrid();
                    BindEmptyPaymtCriteriaGrid();
                }
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
            }

            function GetPaymtTempFailure(result) {
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                alert(result.get_message());
            }

            function rgPaymtTemp_OnRowDataBound(sender, args) {
                if (document.getElementById("hfPaymtTempID").value == args.get_item().get_dataItem().pay_bat_tmp_id) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                    document.getElementById("hfPaymtTempID").value = "";
                }
                var auto_run_mon_flag = args.get_dataItem()["auto_run_mon_flag"];
                var cbAutoRunMon = args.get_item().findElement("cbAutoRunMon");
                if (cbAutoRunMon != null) {
                    if (auto_run_mon_flag == "Y") {
                        cbAutoRunMon.checked = true;
                    }
                    else {
                        cbAutoRunMon.checked = false;
                    }
                }
                var auto_run_tue_flag = args.get_dataItem()["auto_run_tue_flag"];
                var cbAutoRunTue = args.get_item().findElement("cbAutoRunTue");
                if (cbAutoRunTue != null) {
                    if (auto_run_tue_flag == "Y") {
                        cbAutoRunTue.checked = true;
                    }
                    else {
                        cbAutoRunTue.checked = false;
                    }
                }
                var auto_run_wed_flag = args.get_dataItem()["auto_run_wed_flag"];
                var cbAutoRunWed = args.get_item().findElement("cbAutoRunWed");
                if (cbAutoRunWed != null) {
                    if (auto_run_wed_flag == "Y") {
                        cbAutoRunWed.checked = true;
                    }
                    else {
                        cbAutoRunWed.checked = false;
                    }
                }
                var auto_run_thu_flag = args.get_dataItem()["auto_run_thu_flag"];
                var cbAutoRunThu = args.get_item().findElement("cbAutoRunThu");
                if (cbAutoRunThu != null) {
                    if (auto_run_thu_flag == "Y") {
                        cbAutoRunThu.checked = true;
                    }
                    else {
                        cbAutoRunThu.checked = false;
                    }
                }
                var auto_run_fri_flag = args.get_dataItem()["auto_run_fri_flag"];
                var cbAutoRunFri = args.get_item().findElement("cbAutoRunFri");
                if (cbAutoRunFri != null) {
                    if (auto_run_fri_flag == "Y") {
                        cbAutoRunFri.checked = true;
                    }
                    else {
                        cbAutoRunFri.checked = false;
                    }
                }
                var send_email_flag = args.get_dataItem()["send_email_flag"];
                var cbSndEmail = args.get_item().findElement("cbSndEmail");
                if (cbSndEmail != null) {
                    if (send_email_flag == "Y") {
                        cbSndEmail.checked = true;
                    }
                    else {
                        cbSndEmail.checked = false;
                    }
                }
            }

            function rgPaymtTemp_OnRowSelecting(sender, args) {
                document.getElementById("<%= hfSelPaymtTemp.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pay_bat_tmp_id");
                $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                BindPayBatchCriteria();
            }
            // ---------------------- Payment Batch Template Ends --------------------------- //

            // ---------------------- Payment Batch Criteria Starts ------------------------- //

            function rgPayBatchCriteria_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    browserWinHeight = document.documentElement.clientHeight;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    browserWinHeight = document.body.clientHeight;
                }
                if ($telerik.findElement($find("<%= rgPayBatchCriteria.ClientID%>").get_element(), "lnkPaymtTempDtlShwFltr").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight * 0.20;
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
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find("<%= rgPayBatchCriteria.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgPayBatchCriteria.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgPayBatchCriteria.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgPayBatchCriteria.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgPayBatchCriteria_OnCommand(sender, args) {
                args.set_cancel(true);
                var rgPayBatchCriteria = $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView();
                if (clearFilter == "NO") {
                    if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        rgPayBatchCriteria.clearSelectedItems();
                        $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                        BindPayBatchCriteria();
                    }
                }
                if (args.get_commandName() == "Edit") {
                    PaymntCriteriaMode = "UPDATE";
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    document.getElementById("<%= hfPayCriteriaID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_cri_id");
                    
                    var BankAcc = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bnk_acc_id");
                    if (BankAcc != null) {
                        $find("<%= rcbBnkAcc.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bnk_acc_code"));
                        $find("<%= rcbBnkAcc.ClientID %>").set_value(BankAcc);
                    }
                    else {
                        $find("<%= rcbBnkAcc.ClientID %>").set_text("");
                        $find("<%= rcbBnkAcc.ClientID %>").set_value("");
                        $find("<%= rcbBnkAcc.ClientID %>").clearSelection();
                        $find("<%= rcbBnkAcc.ClientID %>").clearItems();
                    }

                    var GrpID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_id");
                    if (GrpID != null) {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_num"));
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpID);
                    }
                    else {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text("");
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value("");
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearItems();
                    }

                    var ProvSSN = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ProPtyID");
                    if (ProvSSN != null) {
                        $find("<%= rcbProviderSSN.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ProFidSSN"));
                        $find("<%= rcbProviderSSN.ClientID %>").set_value(ProvSSN);
                    }
                    else {
                        $find("<%= rcbProviderSSN.ClientID %>").set_text("");
                        $find("<%= rcbProviderSSN.ClientID %>").set_value("");
                        $find("<%= rcbProviderSSN.ClientID %>").clearSelection();
                        $find("<%= rcbProviderSSN.ClientID %>").clearItems();
                    }

                    var FormTyp = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("frm_typ_id");
                    if (FormTyp != null) {
                        $find("<%= rcbClmFrmTyp.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("frm_typ_code"));
                        $find("<%= rcbClmFrmTyp.ClientID %>").set_value(FormTyp);
                    }
                    else {
                        $find("<%= rcbClmFrmTyp.ClientID %>").set_text("");
                        $find("<%= rcbClmFrmTyp.ClientID %>").set_value("");
                        $find("<%= rcbClmFrmTyp.ClientID %>").clearSelection();
                        $find("<%= rcbClmFrmTyp.ClientID %>").clearItems();
                    }

                    var ClaimRef = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("claim_ref");
                    if (ClaimRef != null) {
                        $find("<%= rntbClaimNum.ClientID %>").set_value(ClaimRef);
                        document.getElementById("<%= hfClmHdrId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("clm_hdr_id");
                    }
                    else {
                        $find("<%= rntbClaimNum.ClientID %>").set_value("");
                        document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                    }

                    var EmpSSN = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EmpPtyID");
                    if (EmpSSN != null) {
                        $find("<%= rcbEmployeeSSN.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EmpFidSSN"));
                        $find("<%= rcbEmployeeSSN.ClientID %>").set_value(EmpSSN);
                    }
                    else {
                        $find("<%= rcbEmployeeSSN.ClientID %>").set_text("");
                        $find("<%= rcbEmployeeSSN.ClientID %>").set_value("");
                        $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                        $find("<%= rcbEmployeeSSN.ClientID %>").clearItems();

                    }

                    var RepLoc = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("rep_loc_id");
                    if (RepLoc != null) {
                        $find("<%= rcbRepLoc.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("rep_loc_code"));
                        $find("<%= rcbRepLoc.ClientID %>").set_value(RepLoc);
                    }
                    else {
                        $find("<%= rcbRepLoc.ClientID %>").set_text("");
                        $find("<%= rcbRepLoc.ClientID %>").set_value("");
                        $find("<%= rcbRepLoc.ClientID %>").clearSelection();
                        $find("<%= rcbRepLoc.ClientID %>").clearItems();
                    }
                    $find("<%= rwPaymntCriteria.ClientID %>").set_title("Edit Payment Batch Criteria");
                    $find("<%= rwPaymntCriteria.ClientID %>").show();
                    $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                }
                if (args.get_commandName() == "Delete") {
                    PaymntCriteriaMode = "DELETE";
                    if (confirm("Are you sure you want to delete the Payment Batch Criteria?")) {
                        PageMethods.GetPayCriteriaSave(PaymntCriteriaMode, document.getElementById("<%= hfPaymtTempID.ClientID %>").value, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_bat_cri_id"), ""
                                                    , "", "", "", "", "", "", GetPayCriteriaSaveSuccess, GetPayCriteriaSaveFailure);
                    }
                }
            }

            function rgPayBatchCriteria_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfPayCriteriaID.ClientID%>").value == args.get_item().get_dataItem().pay_bat_cri_id) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                    document.getElementById("<%= hfPayCriteriaID.ClientID%>").value = "";
                }
            }

            function lnkPaymtTempDtlShwFltr_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%=rgPayBatchCriteria.ClientID %>").get_element(), "lnkPaymtTempDtlClrFltr").style.display = "";
                    rgPayBatchCriteria_OnGridCreated($find("<%= rgPayBatchCriteria.ClientID %>"), '');
                }
                else {
                    $find("<%=rgPayBatchCriteria.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgPayBatchCriteria.ClientID%>").get_element(), "lnkPaymtTempDtlClrFltr").style.display = "none";
                    ClearPaymntBatchCriteria();
                    rgPayBatchCriteria_OnGridCreated($find("<%= rgPayBatchCriteria.ClientID %>"), '');
                }
                return false;
            }

            function lnkPaymtTempDtlClrFltr_OnClientClick(sender, args) {
                ClearPaymntBatchCriteria();
                return false;
            }

            function ClearPaymntBatchCriteria() {
                var rgPayBatchCriteria = $find("<%= rgPayBatchCriteria.ClientID %>");
                var filterRow = $telerik.$(rgPayBatchCriteria.get_element()).find(".rgFilterRow");
                var bnk_acc_code = $telerik.findElement(filterRow[0], "bnk_acc_code");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var ProFidSSN = $telerik.findElement(filterRow[0], "ProFidSSN");
                var frm_typ_code = $telerik.findElement(filterRow[0], "frm_typ_code");
                var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                var EmpFidSSN = $telerik.findElement(filterRow[0], "EmpFidSSN");
                var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");

                rgPayBatchCriteria.get_masterTableView().get_filterExpressions().clear();

                if ($find("<%= rgPaymtTemp.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    BindEmptyPaymtCriteriaGrid();
                }
                else {
                    $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                    BindPayBatchCriteria();
                }
                bnk_acc_code.value = "";
                grp_num.value = "";
                ProFidSSN.value = "";
                frm_typ_code.value = "";
                claim_ref.value = "";
                EmpFidSSN.value = "";
                rep_loc_code.value = ""
            }

            function imgDtlRefresh_OnClientClick(sender, args) {
                $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                BindPayBatchCriteria();
                return false;
            }

            function BindEmptyPaymtCriteriaGrid() {
                var rgPayBatchCriteria = $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView();
                rgPayBatchCriteria.clearSelectedItems();
                rgPayBatchCriteria.set_virtualItemCount(0);
                rgPayBatchCriteria.set_dataSource(new Array());
                rgPayBatchCriteria.dataBind();
                rgPayBatchCriteria_OnGridCreated($find("<%= rgPayBatchCriteria.ClientID %>"), '');
            }

            function BindPayBatchCriteria(sender, args) {
                var rgPayBatchCriteria = $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView();
                PageMethods.GetPayBatchCriteria(document.getElementById("<%= hfSelPaymtTemp.ClientID %>").value, rgPayBatchCriteria.get_currentPageIndex(),
                                                    rgPayBatchCriteria.get_pageSize(), rgPayBatchCriteria.get_sortExpressions().toString(),
                                                    rgPayBatchCriteria.get_filterExpressions().toList(), GetPayBatchCriteriaSuccess, GetPayBatchCriteriaFailure);
            }

            function GetPayBatchCriteriaSuccess(result) {
                var rgPayBatchCriteria = $find("<%= rgPayBatchCriteria.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPayBatchCriteria.set_virtualItemCount(result[0].PaymtBatchCount);
                        rgPayBatchCriteria.set_dataSource(result);
                        rgPayBatchCriteria.clearSelectedItems();
                        rgPayBatchCriteria.dataBind();
                        rgPayBatchCriteria_OnGridCreated($find("<%= rgPayBatchCriteria.ClientID %>"), '');
                        if (rgPayBatchCriteria.get_selectedItems().length == 0)
                            rgPayBatchCriteria.selectItem(rgPayBatchCriteria.get_dataItems()[0].get_element());
                    }
                    else {
                        $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyPaymtCriteriaGrid();
                }
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
            }

            function GetPayBatchCriteriaFailure(result) {
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                alert(result.get_message());
            }

            function rcbCombo_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    sender.set_text(sender.get_selectedItem().get_text());
                    sender.set_value(sender.get_selectedItem().get_value());
                    sender.commitChanges();
                }
            }

            function rcbRepLoc_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["rep_loc_id"] = sender.get_value();
            }

            function rcbSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["pty_id"] = sender.get_value();
            }
            // -------------------- Payment Batch Criteria Ends --------------------- //

            function cbInActive_OnClick(sender) {
                var cbInActive = document.getElementById("<%= cbInActive.ClientID %>");
                if (cbInActive.checked == true) {
                    cbInActive = "Y";
                    BindPaymtTemp();
                }
                else {
                    cbInActive = "N";
                    BindPaymtTemp();
                }
            }

            function rgSearchTemplate_OnGridCreated(sender, args) {
                var browserWinHeight = window.innerHeight;
                var providerHt = browserWinHeight - 400;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (providerHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = providerHt + "px";
                }
            }

            function BindEmptySearchWindow() {
                var rgSearchTemplate = $find("<%= rgSearchTemplate.ClientID %>").get_masterTableView();
                rgSearchTemplate.clearSelectedItems();
                rgSearchTemplate.set_virtualItemCount(0);
                rgSearchTemplate.set_dataSource(new Array());
                rgSearchTemplate.dataBind();
                rgSearchTemplate_OnGridCreated($find("<%= rgSearchTemplate.ClientID %>"), '');
            }

            function rwSearchTemplate_OnClientShow(sender, args) {
                rgSearchTemplate_OnGridCreated($find("<%= rgSearchTemplate.ClientID %>"), '');
                if ($find("<%= rwSearchTemplate.ClientID %>") != null) {
                    $find("<%= rwSearchTemplate.ClientID %>").set_height(document.getElementById("<%= tblSearchTemp.ClientID %>").clientHeight + 70 + "px");
                }
            }

            function rbSearch_OnClientClicking(sender, args) {
                var rcbColumnContxt = $find("<%= rcbColumnContxt.ClientID %>");
                var rtbValue = $find("<%= rtbValue.ClientID %>");
                var cbInActive = document.getElementById("<%= cbInActive.ClientID %>");
                if (rtbValue.get_value() == "") {
                    if (rcbColumnContxt.get_value() == "BANK_ACCT") {
                        alert("Incorrect bank account.  Please retry");
                        args.set_cancel(true);
                    }
                    else if (rcbColumnContxt.get_value() == "GRP_NUM") {
                        alert("Incorrect Group number.  Please retry");
                        args.set_cancel(true);
                    }
                    else if (rcbColumnContxt.get_value() == "PROV_TIN") {
                        alert("Incorrect provider TIN. Please retry");
                        args.set_cancel(true);
                    }
                    else if (rcbColumnContxt.get_value() == "FORM_TYPE") {
                        alert("Incorrect Form type. Please retry");
                        args.set_cancel(true);
                    }
                }
                else {
                    $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                    PageMethods.GetSearch(rcbColumnContxt.get_value(), rtbValue.get_value().trim(), cbInActive.checked, GetSearchSuccess, GetSearchFailure);
                }
            }

            function GetSearchSuccess(result) {
                var rgSearchTemplate = $find("<%= rgSearchTemplate.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgSearchTemplate.set_virtualItemCount(result[0].Rows);
                        rgSearchTemplate.set_dataSource(result);
                        rgSearchTemplate.clearSelectedItems();
                        rgSearchTemplate.dataBind();
                        rgSearchTemplate_OnGridCreated($find("<%= rgSearchTemplate.ClientID %>"), '');
                    }
                    else {
                        $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptySearchWindow();

                }
                $find("<%= rwSearchTemplate.ClientID %>").show();
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                var title = "Template found for the search criteria- " + $find("<%= rcbColumnContxt.ClientID %>").get_text() + ": " + $find("<%= rtbValue.ClientID %>").get_value().toUpperCase();
                $find("<%= rwSearchTemplate.ClientID %>").set_title(title);
            }

            function GetSearchFailure(result) {
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                alert(result.get_message());
            }

            function rwSearchTemplate_OnClientClose(sender, args) {
                $find("<%= ralpPaymtTemplate.ClientID %>").hide("<%= tblPaymtTemplate.ClientID  %>");
                $find("<%= rwSearchTemplate.ClientID %>").close();
            }
            // -------------------- Payment Batch Template Window Starts -------------------------- //

            function rgSearchTemplate_OnCommand(sender, args) {
            }

            function rcbPayBatType_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate("vgPaymntHdrWind");
            }

            function rcbPayBatType_OnClientDropDownClosed(sender, args) {
                Page_ClientValidate("vgPaymntHdrWind");
            }

            function imgAddRecordTemp_OnClientClick(sender, args) {
                PaymntBatchMode = "INSERT";
                var rcbReceipType = $find("<%= rcbReceipType.ClientID %>");
                var rcbPrintMethod = $find("<%= rcbPrintMethod.ClientID %>");
                var rcbPayBatType = $find("<%= rcbPayBatType.ClientID %>");
                document.getElementById("<%= hfPaymtTempID.ClientID %>").value = "";
                $find("<%= rtbTemplate.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                $find("<%= rntbSeq.ClientID %>").set_value("0");
                document.getElementById("<%= cbAutoRunMon.ClientID %>").checked = false;
                document.getElementById("<%= cbAutoRunTue.ClientID %>").checked = false;
                document.getElementById("<%= cbAutoRunWed.ClientID %>").checked = false;
                document.getElementById("<%= cbAutoRunThu.ClientID %>").checked = false;
                document.getElementById("<%= cbAutoRunFri.ClientID %>").checked = false;
                document.getElementById("<%= cbSndEmail.ClientID %>").checked = false;

                rcbReceipType.set_text("All");
                rcbReceipType.set_value("All");
                rcbPrintMethod.set_text("PITNEY");
                rcbPrintMethod.set_value("PITNEY");
                rcbPayBatType.set_text("");
                rcbPayBatType.set_value("");
                rcbPayBatType.clearSelection();
                rcbPayBatType.clearItems();

                $find("<%= rwPaymntTemp.ClientID %>").set_title("Add Payment Batch Template");
                $find("<%= rwPaymntTemp.ClientID %>").show();
                $find("<%= rtbTemplate.ClientID %>").focus();
                return false;
            }

            function rbPaymntCancel_OnClientClicked(sender, args) {
                $find("<%= rwPaymntTemp.ClientID %>").close();
            }

            function rbPaymntSave_OnClientClicked(sender, args) {
                if (!Page_ClientValidate("vgPaymntHdrWind")) {
                    return false;
                }
                else {
                    var template = $find("<%= rtbTemplate.ClientID %>").get_value().trim();
                    var description = $find("<%= rtbDesc.ClientID %>").get_value().trim();
                    var seq = $find("<%= rntbSeq.ClientID %>").get_value();
                    var monFlag = document.getElementById("<%= cbAutoRunMon.ClientID %>").checked == true ? "Y" : "N";
                    var tueFlag = document.getElementById("<%= cbAutoRunTue.ClientID %>").checked == true ? "Y" : "N";
                    var wedFlag = document.getElementById("<%= cbAutoRunWed.ClientID %>").checked == true ? "Y" : "N";
                    var thuFlag = document.getElementById("<%= cbAutoRunThu.ClientID %>").checked == true ? "Y" : "N";
                    var friFlag = document.getElementById("<%= cbAutoRunFri.ClientID %>").checked == true ? "Y" : "N";
                    var sendEmailFlag = document.getElementById("<%= cbSndEmail.ClientID %>").checked == true ? "Y" : "N";
                    var recipientType = $find("<%= rcbReceipType.ClientID %>").get_value();
                    var printMethod = $find("<%= rcbPrintMethod.ClientID %>").get_value();
                    var batchType = $find("<%= rcbPayBatType.ClientID %>").get_value();

                    $find("<%=ralpPaymtTemplate.ClientID%>").show("<%= rwPaymntTemp.ClientID %>_C");
                    PageMethods.GetPaymntBatch(PaymntBatchMode, document.getElementById("<%= hfPaymtTempID.ClientID %>").value, template, description, seq, monFlag, tueFlag, wedFlag, thuFlag,
                                      friFlag, sendEmailFlag, recipientType, printMethod, batchType, GetPaymntBatchSuccess, GetPaymntBatchFailure);
                    return false;
                }
            }

            function GetPaymntBatchSuccess(result) {
                $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntTemp.ClientID %>_C");
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rwPaymntTemp.ClientID %>").close();
                    document.getElementById("<%= hfPaymtTempID.ClientID %>").value = result.split("|")[1];
                    BindPaymtTemp();
                }
                else {
                    alert(result.split("|")[1]);
                }
                return false;
            }

            function GetPaymntBatchFailure(result) {
                $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntTemp.ClientID %>_C");
                alert(result.get_message());
                return false;
            }
            // -------------------- Payment Batch Template Window Ends -------------------------- //      

            // -------------------- Payment Batch Criteria Window Starts ----------------------- //

            function imgAddBtnDtl_OnClientClick(sender, args) {
                PaymntCriteriaMode = "INSERT";
                document.getElementById("<%= hfPayCriteriaID.ClientID %>").value = "";
                var rcbBnkAcc = $find("<%= rcbBnkAcc.ClientID %>");
                var ucGroupForGrid = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                var rcbProviderSSN = $find("<%= rcbProviderSSN.ClientID %>");
                var rcbClmFrmTyp = $find("<%= rcbClmFrmTyp.ClientID %>");
                var rcbEmployeeSSN = $find("<%= rcbEmployeeSSN.ClientID %>");
                var rcbRepLoc = $find("<%= rcbRepLoc.ClientID %>");

                rcbBnkAcc.set_text("");
                rcbBnkAcc.set_value("");
                rcbBnkAcc.clearSelection();
                rcbBnkAcc.clearItems();

                ucGroupForGrid.set_text("");
                ucGroupForGrid.set_value("");
                ucGroupForGrid.clearSelection();
                ucGroupForGrid.clearItems();

                rcbProviderSSN.set_text("");
                rcbProviderSSN.set_value("");
                rcbProviderSSN.clearSelection();
                rcbProviderSSN.clearItems();

                rcbClmFrmTyp.set_text("");
                rcbClmFrmTyp.set_value("");
                rcbClmFrmTyp.clearSelection();
                rcbClmFrmTyp.clearItems();

                rcbEmployeeSSN.set_text("");
                rcbEmployeeSSN.set_value("");
                rcbEmployeeSSN.clearSelection();
                rcbEmployeeSSN.clearItems();

                rcbRepLoc.set_text("");
                rcbRepLoc.set_value("");
                rcbRepLoc.clearSelection();
                rcbRepLoc.clearItems();

                $find("<%= rntbClaimNum.ClientID %>").set_value("");
                $find("<%= rwPaymntCriteria.ClientID %>").set_title("Add Payment Batch Criteria");
                $find("<%= rwPaymntCriteria.ClientID %>").show();
                $find("<%= rcbBnkAcc.ClientID %>").focus;
                return false;
            }

            function rbCancelDtl_OnClientClicked(sender, args) {
                document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                $find("<%= rwPaymntCriteria.ClientID %>").close();
            }

            function rcbComboBox_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate("vgPayCriteriaWind");
            }

            function rcbComboBox_OnClientDropDownClosed(sender, args) {
                Page_ClientValidate("vgPayCriteriaWind");
            }

            function rbSaveDtl_OnClientClicked(sender, args) {
                var BankAcc = $find("<%= rcbBnkAcc.ClientID %>").get_value();
                var GrpID = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                var ProvSSN = $find("<%= rcbProviderSSN.ClientID %>").get_value();
                var FormTyp = $find("<%= rcbClmFrmTyp.ClientID %>").get_value();
                var EmpSSN = $find("<%= rcbEmployeeSSN.ClientID %>").get_value();
                var RepLoc = $find("<%= rcbRepLoc.ClientID %>").get_value();
                var ClaimRef = $find("<%= rntbClaimNum.ClientID %>").get_value();
                
                if (BankAcc == "" && GrpID == "" && ProvSSN == "" && FormTyp == "" && EmpSSN == "" && RepLoc == "" && ClaimRef == "") {
                    alert("Add atleast one criteria or cancel inserting.")
                    return false;
                }
                else {
                    $find("<%=ralpPaymtTemplate.ClientID%>").show("<%= rwPaymntCriteria.ClientID %>_C");
                    PageMethods.GetPayCriteriaSave(PaymntCriteriaMode, document.getElementById("<%= hfSelPaymtTemp.ClientID %>").value, document.getElementById("<%= hfPayCriteriaID.ClientID %>").value,
                                                        BankAcc, GrpID, ProvSSN, FormTyp, EmpSSN, RepLoc, document.getElementById("<%= hfClmHdrId.ClientID %>").value, GetPayCriteriaSaveSuccess, GetPayCriteriaSaveFailure);
                    return false;
                }
            }

            function GetPayCriteriaSaveSuccess(result) {
                $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntCriteria.ClientID %>_C");
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rwPaymntCriteria.ClientID %>").close();
                    document.getElementById("<%= hfPayCriteriaID.ClientID %>").value = result.split("|")[1];
                    $find("<%= ralpPaymtTemplate.ClientID %>").show("<%= tblPaymtTemplate.ClientID  %>");
                    BindPayBatchCriteria();
                }
                else {
                    alert(result.split("|")[1]);
                }
                return false;
            }

            function GetPayCriteriaSaveFailure(result) {
                $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntCriteria.ClientID %>_C");
                alert(result.get_message());
                return false;
            }

            function rntbClaimNum_OnValueChanged(sender, args) {
                var claim_ref = sender.get_value();
                if (claim_ref != "") {
                    $find("<%=ralpPaymtTemplate.ClientID%>").show("<%= rwPaymntCriteria.ClientID %>_C");
                    PageMethods.GetClaimDetails(claim_ref, GetClaimRefSuccess, GetClaimRefFailure);
                }
                else {
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                }
            }

            function GetClaimRefSuccess(result) {
                if (result.split("|")[1] == "SUCCESS") {
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = result.split("|")[0];
                    $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntCriteria.ClientID %>_C");
                }
                else {
                    $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntCriteria.ClientID %>_C");
                    document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                    $find("<%= rntbClaimNum.ClientID %>").set_value("");
                    $find("<%= rntbClaimNum.ClientID %>").focus();
                    alert(result.split("|")[0]);
                }
            }

            function GetClaimRefFailure(result) {
                $find("<%=ralpPaymtTemplate.ClientID%>").hide("<%= rwPaymntCriteria.ClientID %>_C");
                document.getElementById("<%= hfClmHdrId.ClientID %>").value = "";
                alert(result.split("|")[0]);
            }

            // -------------------- Payment Batch Criteria Window Ends ----------------------- //    
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPaymtTemplate" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblPaymtTempHdr" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPaymtTemp" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                    Width="100%" ResolvedRenderMode="Classic" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PageSize="50">
                                    <ValidationSettings ValidationGroup="vgPaymentTemp" EnableValidation="true" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <ClientEvents OnGridCreated="rgPaymtTemp_OnGridCreated" OnCommand="rgPaymtTemp_OnCommand"
                                            OnRowDataBound="rgPaymtTemp_OnRowDataBound" OnRowSelecting="rgPaymtTemp_OnRowSelecting" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames=" pay_bat_typ_id,pay_bat_typ_code, pay_bat_tmp_id, pay_bat_tmp_code, description,auto_run_sequence,  auto_run_mon_flag, auto_run_tue_flag, 
                                    auto_run_wed_flag, auto_run_thu_flag, auto_run_fri_flag, send_email_flag, recipient_type, print_method"
                                        Width="100%" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblPayBtchTmep" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="imgAddRecordHdr" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return imgAddRecordTemp_OnClientClick(this);" CommandName="InitInsert"
                                                            ToolTip="Add Payment Batch Template" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddRecordHdr" runat="server" CommandName="InitInsert" Text="Add Payment Batch Template"
                                                            OnClientClick="return imgAddRecordTemp_OnClientClick(this);" SkinID="NoBold"
                                                            ToolTip="Add Payment Batch Template"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkPaymtTempClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkPaymtTempClrFltr_OnClientClick(this);" Visible="true">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkPaymtTempShwFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkPaymtTempShwFltr_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgPaymtTempRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPaymtTempRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PaymtBtchTempEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="pay_bat_tmp_code" FilterControlAltText="Filter pay_bat_tmp_code column"
                                                HeaderText="Template" SortExpression="pay_bat_tmp_code" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="pay_bat_tmp_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                HeaderText="Description" FilterControlWidth="70%" SortExpression="description"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="description">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="400px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="400px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="auto_run_sequence" FilterControlWidth="50%" FilterControlAltText="Filter auto_run_sequence column"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Seq"
                                                DataType="System.Int32" SortExpression="auto_run_sequence" UniqueName="auto_run_sequence">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="auto_run_mon_flag" FilterControlAltText="Filter auto_run_mon_flag column"
                                                FilterControlWidth="95%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                HeaderText="Mon?" SortExpression="auto_run_mon_flag" UniqueName="auto_run_mon_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAutoRunMon" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoRunMonFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_run_mon_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="AutoRunMon_OnClientSelectedIndexChanged" Width="100%"
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAutoRunMonFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function AutoRunMon_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("auto_run_mon_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("auto_run_mon_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="auto_run_tue_flag" FilterControlAltText="Filter auto_run_tue_flag column"
                                                FilterControlWidth="100%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                HeaderText="Tue?" SortExpression="auto_run_tue_flag" UniqueName="auto_run_tue_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAutoRunTue" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoRunTueFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_run_tue_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="AutoRunTue_OnClientSelectedIndexChanged" Width="100%"
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAutoRunTueFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function AutoRunTue_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("auto_run_tue_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("auto_run_tue_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="auto_run_wed_flag" FilterControlAltText="Filter auto_run_wed_flag column"
                                                FilterControlWidth="100%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                HeaderText="Wed?" SortExpression="auto_run_wed_flag" UniqueName="auto_run_wed_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAutoRunWed" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoRunWedFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_run_wed_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="AutoRunWed_OnClientSelectedIndexChanged" Width="100%"
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAutoRunWedFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function AutoRunWed_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("auto_run_wed_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("auto_run_wed_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="auto_run_thu_flag" FilterControlAltText="Filter auto_run_thu_flag column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Thu?"
                                                FilterControlWidth="100%" SortExpression="auto_run_thu_flag" UniqueName="auto_run_thu_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAutoRunThu" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoRunThuFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_run_thu_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="AutoRunThu_OnClientSelectedIndexChanged" Width="100%"
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAutoRunThuFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function AutoRunThu_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("auto_run_thu_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("auto_run_thu_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="auto_run_fri_flag" FilterControlAltText="Filter auto_run_fri_flag column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Fri?"
                                                FilterControlWidth="100%" SortExpression="auto_run_fri_flag" UniqueName="auto_run_fri_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAutoRunFri" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAutoRunFriFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("auto_run_fri_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="AutoRunFri_OnClientSelectedIndexChanged" Width="100%"
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAutoRunFriFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function AutoRunFri_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("auto_run_fri_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("auto_run_fri_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="send_email_flag" FilterControlAltText="Filter send_email_flag column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Email?"
                                                FilterControlWidth="100%" SortExpression="send_email_flag" UniqueName="send_email_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSndEmail" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbSndEmailFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("send_email_flag").CurrentFilterValue %>'
                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="SndEmailFlg_OnClientSelectedIndexChanged"
                                                        Width="100%" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbSndEmailFlg" runat="server">
                                                        <script type="text/javascript">
                                                            function SndEmailFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("send_email_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("send_email_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="recipient_type" FilterControlAltText="Filter recipient_type column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Recipient Type "
                                                FilterControlWidth="70%" SortExpression="recipient_type" UniqueName="recipient_type">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFltrRecptType" runat="server" AutoPostBack="false" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("recipient_type").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbFltrRecptType_OnClientSelectedIndexChanged"
                                                        MarkFirstMatch="true" Filter="StartsWith" Width="100%" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="ALL" runat="server" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Provider" Value="PROVIDER" runat="server" />
                                                            <telerik:RadComboBoxItem Text="Employee" Value="EMPLOYEE" runat="server" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbFltrRecptType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbFltrRecptType_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "ALL")
                                                                    tableView.filter("recipient_type", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("recipient_type", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ClientItemTemplate>
                                                       #= recipient_type #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="print_method" FilterControlAltText="Filter print_method column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Print Method"
                                                FilterControlWidth="70%" SortExpression="print_method" UniqueName="print_method">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFltrPrntMthd" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("print_method").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbFltrPrntMthd_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" MarkFirstMatch="true" Width="100%" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" runat="server" />
                                                            <telerik:RadComboBoxItem Text="PITNEY" Value="PITNEY" runat="server" />
                                                            <telerik:RadComboBoxItem Text="DIRECT" Value="DIRECT" runat="server" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbFltrPrntMthd" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbFltrPrntMthd_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("print_method", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("print_method", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ClientItemTemplate>
                                                       #= print_method #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="pay_bat_typ_code" DataType="System.String" FilterControlAltText="Filter pay_bat_typ_code column"
                                                HeaderText="Batch Type" SortExpression="pay_bat_typ_code" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="pay_bat_typ_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter PaymtBtchTmDelCmdClmn column"
                                                CommandName="Delete" UniqueName="PaymtBtchTmDelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 2px;">
                                <asp:Label ID="lblPaymtDtlHdr" runat="server" Text="Payment Batch Criteria"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-top: 2px;">
                                <telerik:RadGrid ID="rgPayBatchCriteria" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                    Width="100%" RenderMode="Classic" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PageSize="50">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgPayBatchCriteria_OnGridCreated" OnCommand="rgPayBatchCriteria_OnCommand"
                                            OnRowDataBound="rgPayBatchCriteria_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" Width="100%"
                                        CommandItemDisplay="Top" ClientDataKeyNames="pay_bat_tmp_id, bnk_acc_id,bnk_acc_code, grp_id, grp_num, clm_hdr_id,claim_ref, 
                                        EmpPtyID, rep_loc_id, rep_loc_code, frm_typ_id, frm_typ_code, pay_bat_cri_id, ProPtyID, ProFidSSN, EmpFidSSN">
                                        <CommandItemTemplate>
                                            <table id="tblPayBtchTmpdtl" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="imgAddBtnDtl" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add Payment Batch Criteria" OnClientClick=" return imgAddBtnDtl_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtnDtl" runat="server" CommandName="InitInsert" Text="Add Payment Batch Criteria"
                                                            SkinID="NoBold" ToolTip="Add Payment Batch Criteria" OnClientClick=" return imgAddBtnDtl_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkPaymtTempDtlClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick=" return lnkPaymtTempDtlClrFltr_OnClientClick(this);" Visible="true">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkPaymtTempDtlShwFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick=" return lnkPaymtTempDtlShwFltr_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgDtlRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgDtlRefresh_OnClientClick (this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PaymtBtchCritEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="bnk_acc_code" FilterControlAltText="Filter bnk_acc_code column"
                                                DataType="System.String" HeaderText="Bank Account" SortExpression="bnk_acc_code"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                UniqueName="bnk_acc_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                DataType="System.String" HeaderText="Group Num" SortExpression="grp_num" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="grp_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ProFidSSN" FilterControlAltText="Filter ProFidSSN column"
                                                DataType="System.String" HeaderText="Provider FID/SSN" SortExpression="ProFidSSN"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                UniqueName="ProFidSSN">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="frm_typ_code" FilterControlAltText="Filter frm_typ_code column"
                                                DataType="System.String" HeaderText="Form Type" SortExpression="frm_typ_code"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                UniqueName="frm_typ_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                                DataType="System.String" HeaderText="Claim Ref" SortExpression="claim_ref" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="claim_ref">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="EmpFidSSN" FilterControlAltText="Filter EmpFidSSN column"
                                                DataType="System.String" HeaderText="Employee SSN" SortExpression="EmpFidSSN"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                UniqueName="EmpFidSSN">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                                DataType="System.String" HeaderText="Location" SortExpression="rep_loc_code"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                UniqueName="rep_loc_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter PaymtBtchcritDelClmn column"
                                                CommandName="Delete" UniqueName="PaymtBtchcritDelCmdClmn" ConfirmTextFields="">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-left: 5%; padding-top: 10px">
                                <table id="tblControl" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <asp:CheckBox ID="cbInActive" runat="server" AutoPostBack="false" Checked="false"
                                                OnClick="return cbInActive_OnClick(this);" Text="Inactive?" />
                                            &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                                            <asp:Label ID="lblColumn" runat="server" Text="Column"></asp:Label>
                                            <telerik:RadComboBox ID="rcbColumnContxt" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" TabIndex="1"
                                                OnClientSelectedIndexChanged="rcbCombo_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bank Account" Value="BANK_ACCT" runat="server" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Group Num" Value="GRP_NUM" runat="server" />
                                                    <telerik:RadComboBoxItem Text="Provider TIN" Value="PROV_TIN" runat="server" />
                                                    <telerik:RadComboBoxItem Text="Form Type" Value="FORM_TYPE" runat="server" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblValue" runat="server" Text="Value"></asp:Label>
                                            <telerik:RadTextBox ID="rtbValue" runat="server" Style="text-transform: uppercase"
                                                TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <telerik:RadButton ID="rbSearch" runat="server" Text="Search" TabIndex="3" AutoPostBack="false"
                                                OnClientClicking="rbSearch_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPayTempWindow" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwPaymntTemp" runat="server" Modal="true" VisibleStatusbar="false"
                                    Behaviors="Move, Close" Width="700px" Height="250px">
                                    <ContentTemplate>
                                        <table id="tblHdrWindow" width="100%">
                                            <tr>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 85px">
                                                            <asp:Label ID="lblTemplate" runat="server" Width="50px" Text="Template:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 135px">
                                                            <telerik:RadTextBox ID="rtbTemplate" runat="server" MaxLength="10" TabIndex="4" Style="text-transform: uppercase"
                                                                Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 80px">
                                                            <asp:Label ID="lblDesc" runat="server" Width="70px" Text="Description:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" TabIndex="5" Style="text-transform: uppercase"
                                                                Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 70px">
                                                            <asp:Label ID="lblSeq" runat="server" Width="30px" Text="Seq:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <telerik:RadNumericTextBox ID="rntbSeq" runat="server" TabIndex="6" NumberFormat-DecimalDigits="0"
                                                                Style="text-align: right" Width="120px" MaxLength="3" ValidationGroup="vgPaymntHdrWind"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblSeqVal" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvSeqVal" runat="server" ForeColor="Red" ControlToValidate="rntbSeq"
                                                                ErrorMessage="Please enter Seq" ValidationGroup="vgPaymntHdrWind" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 78px">
                                                            <asp:Label ID="lblAutoRunMon" runat="server" Text="Mon?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 142px">
                                                            <asp:CheckBox ID="cbAutoRunMon" runat="server" TabIndex="7" CssClass="SmallCheckbox" />
                                                        </td>
                                                        <td align="left" valign="top" style="width: 74px">
                                                            <asp:Label ID="lblAutoRunTue" runat="server" Text="Tue?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 135px">
                                                            <asp:CheckBox ID="cbAutoRunTue" runat="server" TabIndex="8" CssClass="SmallCheckbox" />
                                                        </td>
                                                        <td align="left" valign="top" style="width: 64px">
                                                            <asp:Label ID="lblAutoRunWed" runat="server" Text="Wed?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <asp:CheckBox ID="cbAutoRunWed" runat="server" TabIndex="9" CssClass="SmallCheckbox" />
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 78px">
                                                            <asp:Label ID="lblAutoRunThu" runat="server" Text="Thu?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 142px">
                                                            <asp:CheckBox ID="cbAutoRunThu" runat="server" TabIndex="10" CssClass="SmallCheckbox" />
                                                        </td>
                                                        <td align="left" valign="top" style="width: 74px">
                                                            <asp:Label ID="lblAutoRunFri" runat="server" Text="Fri?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 135px">
                                                            <asp:CheckBox ID="cbAutoRunFri" runat="server" TabIndex="11" CssClass="SmallCheckbox" />
                                                        </td>
                                                        <td align="left" valign="top" style="width: 64px">
                                                            <asp:Label ID="lblSndEmail" runat="server" Text="Email?:"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <asp:CheckBox ID="cbSndEmail" runat="server" TabIndex="12" CssClass="SmallCheckbox" />
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="white-space: nowrap; width: 85px">
                                                            <asp:Label ID="lblRecipientType" runat="server" Text="Recipient Type: "></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 132px">
                                                            <telerik:RadComboBox ID="rcbReceipType" runat="server" MarkFirstMatch="true" DropDownWidth="120px"
                                                                AppendDataBoundItems="true" Width="120px" HighlightTemplatedItems="true" Filter="StartsWith"
                                                                TabIndex="13" EnableLoadOnDemand="true" ValidationGroup="vgPaymntHdrWind" EmptyMessage="Select"
                                                                OnClientKeyPressing="OnClientKeyPressing">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" runat="server" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Provider" Value="PROVIDER" runat="server" />
                                                                    <telerik:RadComboBoxItem Text="Employee" Value="EMPLOYEE" runat="server" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblRecipTypImp" runat="server" Text="*" SkinID="clserror" ForeColor="Red"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvRecType" runat="server" Display="Dynamic" ForeColor="Red"
                                                                ErrorMessage="Please select Recipient Type" ControlToValidate="rcbReceipType"
                                                                ValidationGroup="vgPaymntHdrWind"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td align="left" valign="top" style="white-space: nowrap; width: 80px">
                                                            <asp:Label ID="lblPrintMethod" runat="server" Width="70px" Text="Print Method: "></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <telerik:RadComboBox ID="rcbPrintMethod" runat="server" MarkFirstMatch="true" Width="120px"
                                                                AppendDataBoundItems="true" TabIndex="14" Filter="StartsWith" EmptyMessage="Select"
                                                                HighlightTemplatedItems="true" ValidationGroup="vgPaymntHdrWind" EnableLoadOnDemand="true"
                                                                OnClientKeyPressing="OnClientKeyPressing">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="PITNEY" Value="PITNEY" runat="server" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="DIRECT" Value="DIRECT" runat="server" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblPntMethodImp" runat="server" Text="*" SkinID="clserror" ForeColor="Red"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvPrintMethod" runat="server" Display="Dynamic"
                                                                ForeColor="Red" ErrorMessage="Please select Print Method" ControlToValidate="rcbPrintMethod"
                                                                ValidationGroup="vgPaymntHdrWind"></asp:RequiredFieldValidator>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 70px">
                                                            <asp:Label ID="lblPayBatTyp" runat="server" Width="70px" Text="Batch Type:" Style="white-space: nowrap;"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 130px">
                                                            <telerik:RadComboBox ID="rcbPayBatType" runat="server" MarkFirstMatch="True" AppendDataBoundItems="True"
                                                                TabIndex="15" Width="120px" ResolvedRenderMode="Classic" AutoPostBack="false"
                                                                Filter="StartsWith" DropDownWidth="250px" ValidationGroup="vgPaymntHdrWind" HighlightTemplatedItems="true"
                                                                EnableLoadOnDemand="true" DataTextField="pay_bat_typ_code" DataValueField="pay_bat_typ_id"
                                                                OnClientSelectedIndexChanged="rcbPayBatType_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPayBatType_OnClientDropDownClosed"
                                                                OnClientKeyPressing="OnClientKeyPressing">
                                                                <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetBatchType">
                                                                </WebServiceSettings>
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 120px; vertical-align: top">
                                                                                <asp:Label ID="lblBatchTyp" runat="server" Text="Batch Type"></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblBatchTypDes" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                   <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 120px; vertical-align: top">
                                                                                #= Text # 
                                                                            </td>
                                                                            <td>
                                                                                 #= Attributes.description #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ClientItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblPayBatTypeImp" runat="server" Text="*" SkinID="clserror" ForeColor="Red"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvPayBatType" runat="server" Display="Dynamic" ForeColor="Red"
                                                                ErrorMessage="Please select Batch Type" ControlToValidate="rcbPayBatType" ValidationGroup="vgPaymntHdrWind"></asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr align="center">
                                                        <td colspan="4" width="700px" align="center" valign="top">
                                                            <telerik:RadButton ID="rbPaymntSave" runat="server" Text="Save" ValidationGroup="vgPaymntHdrWind"
                                                                AutoPostBack="false" Width="50px" TabIndex="16" OnClientClicked="rbPaymntSave_OnClientClicked">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbPaymntCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                CausesValidation="false" TabIndex="17" OnClientClicked="rbPaymntCancel_OnClientClicked">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPayCriteriaWind" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwPaymntCriteria" runat="server" Modal="true" VisibleStatusbar="false"
                                    Behaviors="Move, Close" Width="600px" Height="210px">
                                    <ContentTemplate>
                                        <table id="tblDtlWind" width="100%">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbBnkAcc" runat="server" MarkFirstMatch="True" HighlightTemplatedItems="true"
                                                        ResolvedRenderMode="Classic" DataTextField="bnk_acc_code" TabIndex="18" Width="80%"
                                                        Filter="StartsWith" DropDownWidth="450px" DataValueField="bnk_acc_id" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbComboBox_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblBnkAccHdr" runat="server" Text="Bank Account"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblbnkAccNumhdr" runat="server" Text="Account Number"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 40%">
                                                                        <asp:Label ID="lblBnkAccDesHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 30%">
                                                                       #= Text #
                                                                    </td>
                                                                    <td style="width: 30%">
                                                                      #= Attributes.bnk_acc_num #
                                                                    </td>
                                                                    <td style="width: 40%">
                                                                       #= Attributes.description #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetBankAccount">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num: "></asp:Label>
                                                </td>
                                                <td>
                                                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" style="vertical-align: top" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblProvider" runat="server" Text="Provider FID/SSN: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbProviderSSN" runat="server" AppendDataBoundItems="true"
                                                        AutoPostBack="false" Filter="StartsWith" ResolvedRenderMode="Classic" EnableVirtualScrolling="true"
                                                        TabIndex="19" DropDownWidth="500px" Width="80%" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                        DataTextField="fid_ssn" DataValueField="pty_id" HighlightTemplatedItems="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbCombo_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed"
                                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 20%">
                                                                        <asp:Label ID="lblPtySSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 40%">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 20%">
                                                                        <asp:Label ID="lblPtyDOB" runat="server" Text="DOB"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%">
                                                                        <asp:Label ID="lblPtyGender" runat="server" Text="Gender"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                        <table width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td style="width: 20%">
                                                                        #= Text #       
                                                                </td>
                                                                <td style="width: 40%">
                                                                        #= Attributes.Name # 
                                                                </td>
                                                                <td style="width: 20%">
                                                                        #= Attributes.birth_date # 
                                                                </td>
                                                                <td style="width: 10%">
                                                                        #= Attributes.gender # 
                                                                </td>
                                                            </tr>
                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetProviderSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblFrmTyp" runat="server" Text="Form Type: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbClmFrmTyp" runat="server" MarkFirstMatch="True" DataTextField="frm_typ_code"
                                                        DataValueField="frm_typ_id" HighlightTemplatedItems="true" TabIndex="20" Filter="StartsWith"
                                                        DropDownWidth="250px" Width="82%" ResolvedRenderMode="Classic" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                                        OnClientSelectedIndexChanged="rcbComboBox_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypHdr" runat="server" Text="Form Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 50%">
                                                                        <asp:Label ID="lblFrmTypDesHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                        <table width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td style="width: 50%">
                                                                   #= Text #
                                                                </td>
                                                                <td style="width: 50%">
                                                                   #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetFormType">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblClmRef" runat="server" Text="Claim Ref: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbClaimNum" runat="server" NumberFormat-DecimalDigits="0"
                                                        ClientEvents-OnValueChanged="rntbClaimNum_OnValueChanged" TabIndex="21" Width="80%"
                                                        NumberFormat-GroupSeparator="" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblEmployee" runat="server" Text="Employee SSN: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbEmployeeSSN" runat="server" AppendDataBoundItems="true"
                                                        EnableVirtualScrolling="true" TabIndex="22" DropDownWidth="450px" EmptyMessage=""
                                                        Width="82%" EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="fid_ssn"
                                                        DataValueField="pty_id" HighlightTemplatedItems="true" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbCombo_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="width: 20%">
                                                                        <asp:Label ID="lblPtySSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 35%">
                                                                        <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 35%">
                                                                        <asp:Label ID="lblPtyDOB" runat="server" Text="First Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                        <table width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td style="width: 20%">
                                                                     #= Text #       
                                                                </td>
                                                                <td style="width: 35%">
                                                                     #= Attributes.Name # 
                                                                </td>
                                                                <td style="width: 35%">
                                                                     #= Attributes.first_name # 
                                                                </td>                                                             
                                                            </tr>
                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetEmployeeSSN">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lbllocation" runat="server" Text="Location: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbRepLoc" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                        Width="80%" EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="claim_ref"
                                                        DataValueField="rep_loc_id" EnableVirtualScrolling="true" DropDownWidth="500px"
                                                        TabIndex="23" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbCombo_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbComboBox_OnClientDropDownClosed" OnClientItemsRequesting="rcbRepLoc_OnClientItemsRequesting">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed">
                                                                <tr>
                                                                    <td align="left" style="width: 15%;">
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 30%;">
                                                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 15%;">
                                                                        <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 30%;">
                                                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table  width="100%" style="table-layout: fixed">
                                                                  <tr>
                                                                        <td align="left" style="width: 15%;" >
                                                                            #= Attributes.grp_num #     
                                                                        </td>
                                                                        <td align="left"  style="width: 30%;" >
                                                                            #= Attributes.name #     
                                                                        </td>
                                                                        <td align="left" style="width: 15%;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td align="left"  style="width: 30%;" >
                                                                            #= Attributes.description #     
                                                                        </td>
                                                                   </tr>
                                                             </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreatePaymtTemplate.aspx" Method="GetReportingLocation">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                            <table>
                                                <tr align="center">
                                                    <td colspan="4" width="700px" align="center" valign="top">
                                                        <telerik:RadButton ID="rbSaveDtl" runat="server" Text="Save" ValidationGroup="vgPaymntDtlWind"
                                                            AutoPostBack="false" Width="50px" OnClientClicked="rbSaveDtl_OnClientClicked"
                                                            TabIndex="24">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelDtl" runat="server" Text="Cancel" AutoPostBack="false"
                                                            CausesValidation="false" OnClientClicked="rbCancelDtl_OnClientClicked" TabIndex="25">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfPaymtTempID" runat="server" />
                    <asp:HiddenField ID ="hfSelPaymtTemp" runat ="server" />
                    <asp:HiddenField ID="hfClmHdrId" runat="server" />
                    <asp:HiddenField ID="hfPayCriteriaID" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwSearchTemplate" runat="server" Modal="true" AutoSize="true"
                        OnClientClose="rwSearchTemplate_OnClientClose" VisibleOnPageLoad="false" Behaviors="Move,Close"
                        OnClientShow="rwSearchTemplate_OnClientShow">
                        <ContentTemplate>
                            <table id="tblSearchTemp" runat="server" width="100%" style="table-layout: fixed"
                                cellpadding="0" cellspacing="0">
                                <tr>
                                    <td align="center">
                                        <telerik:RadGrid ID="rgSearchTemplate" runat="server" Width="600px" AutoGenerateColumns="false">
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="150px" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgSearchTemplate_OnGridCreated" OnCommand="rgSearchTemplate_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView ClientDataKeyNames="pay_bat_tmp_id" Width="100%">
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="pay_bat_tmp_code" HeaderText="Template" SortExpression="pay_bat_tmp_code"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top" CurrentFilterFunction="StartsWith"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-Width="20%" ItemStyle-Wrap="false" HeaderStyle-Width="20%">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" HeaderText="Description" SortExpression="description"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top" CurrentFilterFunction="StartsWith"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-Width="70%" ItemStyle-Wrap="true" HeaderStyle-Width="70%">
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
    </div>
    </form>
</body>
</html>
