<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintCarrierChecks.aspx.vb"
    Inherits="MailRoom_PrintCarrierChecks" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPrintCarrChk" runat="server">
    <telerik:RadScriptManager ID="rsmPrintCarrierCheck" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintCarrierCheck" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPrintCarrierCheck" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPrintCarrierCheck">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPrintCarrierCheck" LoadingPanelID="ralpPrintCarrierCheck" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbPrintChecks" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rbCheckFind_OnClientClicked(sender, args) {
                    BindChecklist();
                }

                function BindChecklist() {
                    var pageIndex = "";
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").show("<%= rgCarrierChecks.ClientID %>");
                    var filterCond = "";

                    var masterTableView = $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView();
                    if ($find("<%= rtbBatchId.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND BatchId like '" + $find("<%= rtbBatchId.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rtbBatchName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND BatchName like '" + $find("<%= rtbBatchName.ClientID %>").get_value() + "%'";
                    }
                    if ($find("<%= rcbStatus.ClientID %>").get_checkedItems() != "") {
                        filterCond = filterCond + " AND BatchStatusID IN (" + document.getElementById("<%= hfSelStatusID.ClientID %>").value + ")";
                    }
                    if ($find("<%= rdpCreationDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND CreationDate = '" + $find("<%= rdpCreationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "' ";
                    }
                    wsMailRoom.GetCheckList(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterCond, GetCheckListSuccess, GetCheckListFailure);
                }

                function GetCheckListSuccess(CheckList) {
                    var rgCarrierChecks = $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView();
                    if (CheckList.length > 0) {
                        if (CheckList[0].ErrMsg == "SUCCESS") {
                            rgCarrierChecks.set_virtualItemCount(CheckList[0].RowCount);
                            rgCarrierChecks.set_dataSource(CheckList);
                            rgCarrierChecks.dataBind();
                        }
                        else {
                            alert(CheckList[0].ErrMsg);
                        }
                    }
                    else {
                        CheckListEmptyGrid();
                    }
                    $find("<%= rwCarrierCheckes.ClientID %>").set_height(document.getElementById("<%= tblCarrierChecks.ClientID %>").clientHeight + 50);
                    $find("<%= rtbBatchId.ClientID %>").focus();
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= rgCarrierChecks.ClientID %>");
                    return false;
                }

                function GetCheckListFailure(result) {
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= rgCarrierChecks.ClientID %>");
                    alert(result);
                }

                function CheckListEmptyGrid() {
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwCarrierCheckes.ClientID %>").set_height(document.getElementById("<%= tblCarrierChecks.ClientID %>").clientHeight + 50);
                    $find("<%= rtbBatchId.ClientID %>").focus();
                }

                function rwCarrierCheckes_OnClientClose(sender, args) {
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().dataBind();
                }

                function imgFind_OnClientClicked(sender) {
                    if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        $find("<%= rtbBatchId.ClientID %>").set_value("");
                        $find("<%= rtbBatchName.ClientID %>").set_value("");
                        var rcbStatus = $find("<%= rcbStatus.ClientID %>");
                        var items = rcbStatus.get_checkedItems();
                        var i = 0;
                        while (i < items.length) {
                            items[i].uncheck();
                            i++;
                        }
                        $find("<%= rdpCreationDate.ClientID %>").set_selectedDate("");
                        $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rwCarrierCheckes.ClientID %>").show();
                        CheckListEmptyGrid();
                        return false;
                    }
                }

                function rgCarrierChecks_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfCheckBatId.ClientID %>").value = args.getDataKeyValue("BatchId");
                    $find("<%= rwCarrierCheckes.ClientID %>").close();
                    document.getElementById("<%= btnCheckReturn.ClientID %>").click();
                }

                function rgCheckRegister_OnGridCreated(sender, args) {
                    var browserWinHeight;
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
                    browserWinHeight = (browserWinHeight - 65);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.58;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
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

                function rcbViewOnly_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbRePrintChecks_OnClientClicking(sender, args) {
                    var action = "reprint";
                    var SelectCount = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (document.getElementById("<%= hfCheckBatId.ClientID %>").value == "") {
                        alert("No batch items has been selected..");
                        args.set_cancel(true);
                    }
                    else if (SelectCount == 0) {
                        alert("No batch items has been selected..");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else {
                        var PrintCheckvalue = "";
                        var l_ChkRegId = "";
                        for (var Item = 0; Item < SelectCount; Item++) {
                            l_ChkRegId = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id");
                            if ((PrintCheckvalue != null) && (PrintCheckvalue != "")) {
                                PrintCheckvalue += ",";
                            }
                            PrintCheckvalue += l_ChkRegId;
                        }
                        PageMethods.print_batch(document.getElementById("<%= hfCheckBatId.ClientID %>").value, PrintCheckvalue, action, Reprint_batchSuccess, Reprint_batchFailure);
                    }
                }


                function Reprint_batchSuccess(Result) {                    
                    if (Result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfSelChkId.ClientID %>").value = Result.split("|")[1];
                        call_report()
                    }
                    else {
                        if (Result.split("|")[0] == "REPRINT") {
                            $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().clearSelectedItems();
                        }
                        else {

                            $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                            alert(Result.split("|")[1]);
                        }
                    }
                }

                function Reprint_batchFailure(Result) {
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                    alert(Result.split("|")[1]);
                }

                function rbPrintChecks_OnClientClicking(sender, args) {
                    var SelectCount = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var status = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_status");
                    }
                    var action = "check";
                    if (document.getElementById("<%= hfCheckBatId.ClientID %>").value == "") {
                        alert("No batch items has been selected..");
                        args.set_cancel(true);
                    }
                    else if (SelectCount == 0) {
                        alert("No batch items has been selected..");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }

                    else if (status != "NEW") {
                        args.set_cancel(true);
                        $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().clearSelectedItems();
                    }
                    else {
                        $find("<%= ralpPrintCarrierCheck.ClientID %>").show("<%= tblPrintCarrierCheck.ClientID %>");
                        var PrintCheckvalue = "";
                        var l_ChkRegId = "";
                        PageMethods.GetCheckIsDePosit(document.getElementById("<%= hfCheckBatId.ClientID %>").value, function GetCheckIsDePositSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] == 'FALSE') {
                                    for (var Item = 0; Item < SelectCount; Item++) {
                                        l_ChkRegId = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id");
                                        if ((PrintCheckvalue != null) && (PrintCheckvalue != "")) {
                                            PrintCheckvalue += ",";
                                        }
                                        PrintCheckvalue += l_ChkRegId;
                                    }
                                    PageMethods.print_batch(document.getElementById("<%= hfCheckBatId.ClientID %>").value, PrintCheckvalue, action, print_batchSuccess, print_batchFailure);
                                }
                            }
                            else {
                                alert(result.split("|")[1]);
                                args.set_cancel(true);
                            }
                        }, function GetCheckIsDePositFailure(Result) {
                            $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                            alert(Result.get_message());
                        });
                    }
                }

                function print_batchSuccess(Result) {
                    if (Result.split("|")[0] != "SUCCESS") {
                        alert(Result.split("|")[1]);
                    }
                    else {
                        document.getElementById("<%= hfSelChkId.ClientID %>").value = Result.split("|")[1];
                        call_report();
                    }
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                }

                function print_batchFailure(Result) {
                    alert(Result.split("|")[1]);
                }

                function call_report(sender, args) {
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").show("<%= tblPrintCarrierCheck.ClientID %>");
                    PageMethods.PrintChk($find("<%= rtbBatchId.ClientID %>").get_value(), PrintChkSuccess, PrintChkFailure);
                }

                function PrintChkSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] != "") {
                            //Added by Freeda.S.N(12-Dec-16) for Ajax loading Panel
                            var Param = "+P_CHK_BAT_ID=" + document.getElementById("<%= hfCheckBatId.ClientID %>").value + "+P_REP_ACTION_TYPE=P" + "+P_REP_BATCH_ID=" + result.split("|")[1] + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + document.getElementById("<%= hfSelChkId.ClientID %>").value;
                            var trdxparam = Param + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunPrintCarrierChecksReport(trdxparam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("check_carrier", "PDF", Param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("check_carrier", "PDF", Param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunPrintCarrierChecksReport(trdxparam, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }                            
                    else if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                }

                function PrintChkFailure(result) {
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().rebind();
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPrintCarrierCheck.ClientID %>").hide("<%= tblPrintCarrierCheck.ClientID %>");
                    alert(retval.get_message());
                }

                function rcbStatus_OnClientItemChecked(sender, args) {
                    var Status = "";

                    for (var item = 0; item < sender.get_checkedItems().length; item++) {
                        if (Status == "") {
                            Status = sender.get_checkedItems()[item].get_value();
                        }
                        else {
                            Status = Status + ',' + sender.get_checkedItems()[item].get_value();
                        }
                    }
                    document.getElementById("<%= hfSelStatusID.ClientID %>").value = Status;

                }

                function rgCarrierChecks_OnCommand(sender, args) {
                    BindChecklist()
                    args.set_cancel(true);
                }

                function rgCheckRegister_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_dataItems().length == 0)
                            args.set_cancel(true);
                    }
                }

                function rcbViewOnly_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                        return false;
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
        <table id="tblPrintCarrierCheck" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td align="left" style="width: 100%">
                    <telerik:RadDataForm ID="rdfCarrierChecks" runat="server" DataSourceCount="0" DataSourceID="sdsCheckBatches"
                        Width="100%">
                        <ValidationSettings ValidationGroup="vgtblCarrierBatch" />
                        <EmptyDataTemplate>
                            <table id="tblCarrierBatch" runat="server" width="100%" cellpadding="0">
                                <tr style="white-space: nowrap">
                                    <td rowspan="2" align="center" valign="middle" style="width: 5%">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClicked(this);" />
                                    </td>
                                    <td valign="top" style="width: 15%">
                                        <asp:Label ID="lblBatchId" runat="server" Width="100%" Text="Batch"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 35%">
                                        <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 12%">
                                        <asp:Label ID="lblbatchDate" runat="server" Text="Date"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 20%">
                                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 15%">
                                        <asp:Label ID="lblProcessDate" runat="server" Text="Process Thru Dt"></asp:Label>
                                    </td>
                                </tr>
                                <tr style="white-space: nowrap">
                                    <td valign="top" style="width: 15%">
                                        <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Right">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 35%">
                                        <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="90%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Left">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 12%">
                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="120px">
                                            <DateInput ID="diBatchdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                EnabledStyle-HorizontalAlign="Center" TabIndex="3">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td valign="top" style="width: 20%">
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Width="80%" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Left">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td align="left" valign="top" style="width: 15%">
                                        <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="120px">
                                            <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                EnabledStyle-HorizontalAlign="Center" TabIndex="5">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                            </table>
                        </EmptyDataTemplate>
                        <ItemTemplate>
                            <table id="tblCarrierBatch" runat="server" width="100%" cellpadding="0">
                                <tr style="white-space: nowrap">
                                    <td rowspan="2" align="center" valign="middle" style="width: 5%">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Check Batches" OnClientClick="return imgFind_OnClientClicked(this);" />
                                    </td>
                                    <td valign="top" style="width: 15%">
                                        <asp:Label ID="lblBatchId" runat="server" Width="100%" Text="Batch"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 35%">
                                        <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 12%">
                                        <asp:Label ID="lblbatchDate" runat="server" Text="Date"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 20%">
                                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 15%">
                                        <asp:Label ID="lblProcessDate" runat="server" Text="Process Thru Dt"></asp:Label>
                                    </td>
                                </tr>
                                <tr style="white-space: nowrap">
                                    <td valign="top" style="width: 15%">
                                        <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" Text='<%# Eval("chk_bat_id") %>'
                                            EnabledStyle-HorizontalAlign="Right" ReadOnly="true" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 35%">
                                        <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="90%" Text='<%# Eval("batch_name") %>'
                                            EnabledStyle-HorizontalAlign="Left" ReadOnly="true" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" style="width: 12%">
                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="120px" DbSelectedDate='<%# Eval("batch_date") %>'
                                            Enabled="false">
                                            <DateInput ID="diBatchdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                EnabledStyle-HorizontalAlign="Center" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td valign="top" style="width: 20%">
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Width="80%" ReadOnly="true" Text='<%# Eval("chk_bat_status") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            EnabledStyle-HorizontalAlign="Left" TabIndex="4">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td align="left" valign="top" style="width: 15%">
                                        <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="120px" Enabled="false"
                                            DbSelectedDate='<%# Eval("process_through_date") %>'>
                                            <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                EnabledStyle-HorizontalAlign="Center" Enabled="false" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadDataForm>
                    <asp:SqlDataSource ID="sdsCheckBatches" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                       cb.chk_bat_id
	                                       ,cb.batch_name
	                                       ,cb.batch_date
                                           ,cb.process_through_date
                                           ,cbs.chk_bat_status
	                                   FROM
	                                       check_batches               cb                                                        
	                                       JOIN check_batch_status     cbs  ON (cbs.chk_bat_status_id = cb.chk_bat_status_id)
                                       WHERE
                                           cb.chk_bat_id = :P_CHK_BAT_ID 
	                                       AND cb.recipient_type='CARRIER' ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfCheckBatId" Name="P_CHK_BAT_ID" DbType="Int32"
                                DefaultValue="0" PropertyName="Value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblCarrierBatch" runat="server" width="100%" cellpadding="0">
                        <tr style="white-space: nowrap">
                            <td valign="top" style="width: 5%">
                            </td>
                            <td align="left" valign="top" style="width: 15%">
                                <asp:Label ID="lblView" runat="server" Text="View Only"></asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 15%">
                                <asp:Label ID="lblCheckCount" runat="server" Text="Check Count"></asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 20%">
                                <asp:Label ID="lblBatchTotal" runat="server" Text="Batch Total"></asp:Label>
                            </td>
                            <td valign="top" style="width: 12%">
                            </td>
                            <td align="left" valign="top" style="width: 35%">
                            </td>
                        </tr>
                        <tr style="white-space: nowrap">
                            <td valign="top" style="width: 5%">
                            </td>
                            <td align="left" valign="top" style="width: 15%">
                                <telerik:RadComboBox ID="rcbViewOnly" runat="server" Width="150px" MarkFirstMatch="true"
                                    EmptyMessage="Select" HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="rcbViewOnly_OnClientKeyPressing"
                                    AutoPostBack="true" EnableLoadOnDemand="true" OnClientDropDownOpening="rcbViewOnly_OnClientDropDownOpening">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="New Checks" Value="NEW" />
                                        <telerik:RadComboBoxItem Text="Re-Issue Checks" Value="RE-ISSUE" />
                                        <telerik:RadComboBoxItem Text="Printed Checks" Value="PRINTED" />
                                        <telerik:RadComboBoxItem Text="Void Checks" Value="VOID" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="width: 15%">
                                <telerik:RadNumericTextBox ID="rtbCheckCount" runat="server" ReadOnly="true" Type="Number"
                                    NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="0" EnabledStyle-HorizontalAlign="Right"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top" style="width: 20%">
                                <telerik:RadNumericTextBox ID="rntbTotal" runat="server" ReadOnly="true" Width="85%"
                                    EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td align="left" valign="top" style="width: 12%">
                                <telerik:RadButton ID="rbPrintChecks" runat="server" Text="Print Checks" AutoPostBack="false"
                                    OnClientClicking="rbPrintChecks_OnClientClicking" ToolTip="Enter value for Print Checks">
                                </telerik:RadButton>
                            </td>
                            <td align="left" valign="top" style="width: 35%">
                                <telerik:RadButton ID="rbRePrintChecks" runat="server" OnClientClicking="rbRePrintChecks_OnClientClicking"
                                    AutoPostBack="false" Text="Reprint Checks" ToolTip="Enter value for Reprint Checks">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCheckRegister" runat="server" DataSourceID="sdsCheckregister"
                        AllowSorting="true" GroupPanelPosition="Top" AllowMultiRowSelection="true">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCheckRegister_OnGridCreated" OnCommand="rgCheckRegister_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="chk_reg_id,BatchTotal"
                            AllowMultiColumnSorting="true" EditMode="InPlace" ClientDataKeyNames="chk_reg_id,chk_status"
                            DataSourceID="sdsCheckregister" CommandItemDisplay="Top">
                            <CommandItemSettings ShowAddNewRecordButton="true" />
                            <CommandItemTemplate>
                                <table id="tblCmditem" runat="server" width="100%">
                                    <tr>
                                        <td align="left">
                                            <asp:Label ID="lblCheckHdr" runat="server" Text="Checks"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="selColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                    UniqueName="Edit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="chk_reg_id" DataType="System.Int32" FilterControlAltText="Filter chk_reg_id column"
                                    HeaderText="chk_reg_id" ReadOnly="True" SortExpression="CHK_REG_ID" UniqueName="chk_reg_id"
                                    Visible="false">
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fid_ssn" DataType="System.String" FilterControlAltText="Filter fid_ssn column"
                                    HeaderText="TIN/SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblFidSSN" runat="server" SkinID="NoBold" Text='<%# Eval("fid_ssn") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFidSSN" runat="server" SkinID="NoBold" Text='<%# Eval("fid_ssn") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RecipientName" DataType="System.String" FilterControlAltText="Filter RecipientName column"
                                    HeaderText="Carrier Name" SortExpression="RecipientName" UniqueName="RecipientName">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("RecipientName") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("RecipientName") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="chk_number" DataType="System.Decimal" FilterControlAltText="Filter chk_number column"
                                    HeaderText="Check No" SortExpression="chk_number" UniqueName="chk_number">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCheckNo" runat="server" SkinID="NoBold" Text='<%# Eval("chk_number") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCheckNo" runat="server" SkinID="NoBold" Text='<%# Eval("chk_number") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="chk_date" DataType="System.DateTime" FilterControlAltText="Filter chk_date column"
                                    HeaderText="Date" SortExpression="CHK_DATE" UniqueName="chk_date">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblChkDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_date","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChkDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_date","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="amount_chk" DataType="System.Decimal" FilterControlAltText="Filter amount_chk column"
                                    HeaderText="Check Amount" SortExpression="amount_chk" UniqueName="amount_chk">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAmountChk" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk","{0:n2}") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmountChk" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk","{0:n2}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="chk_status" DataType="System.String" FilterControlAltText="Filter chk_status column"
                                    HeaderText="Status" SortExpression="chk_status" UniqueName="chk_status">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblChkStatus" runat="server" SkinID="NoBold" Text='<%# Eval("chk_status") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChkStatus" runat="server" SkinID="NoBold" Text='<%# Eval("chk_status") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ReprintCount" DataType="System.Int32" FilterControlAltText="Filter ReprintCount column"
                                    HeaderText="Reprints" SortExpression="ReprintCount" UniqueName="ReprintCount">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblReprintCount" runat="server" SkinID="NoBold" Text='<%# Eval("ReprintCount") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReprintCount" runat="server" SkinID="NoBold" Text='<%# Eval("ReprintCount") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="amount_dep" DataType="System.Decimal" FilterControlAltText="Filter amount_dep column"
                                    HeaderText="Deposit Amount" SortExpression="amount_dep" UniqueName="amount_dep">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAmountDep" runat="server" SkinID="NoBold" Text='<%# Eval("amount_dep","{0:n2}") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmountDep" runat="server" SkinID="NoBold" Text='<%# Eval("amount_dep","{0:n2}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="amount_void" DataType="System.Decimal" FilterControlAltText="Filter amount_void column"
                                    HeaderText="Amount Voided" SortExpression="amount_void" UniqueName="amount_void">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAmountVoid" runat="server" SkinID="NoBold" Text='<%# Eval("amount_void") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmountVoid" runat="server" SkinID="NoBold" Text='<%# Eval("amount_void") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMemo" runat="server" Width="95%" Text='<%# Bind("MEMO") %>'
                                            MaxLength="80" TabIndex="6" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemo" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsCheckregister" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
	                                            cr.chk_reg_id
	                                            , cr.CHK_NUMBER
	                                            , cr.CHK_DATE
	                                            , cr.CHK_REG_TYPE
	                                            , cr.AMOUNT_CHK
	                                            , cr.AMOUNT_DEP
	                                            , cr.AMOUNT_VOID
	                                            , cr.MEMO
	                                            , P.fid_ssn
	                                            , cs.chk_status
	                                            , substr(PTY_PKG.GET_PTY_NAME(cr.Pty_id),1, 255)	RecipientName
	                                            , CHK_PKG.GET_REPRINT_COUNT(cr.chk_reg_id)	        ReprintCount
                                                , sum(cr.AMOUNT_CHK)  OVER()                        BatchTotal
                                        FROM
	                                            check_register	cr
	                                            JOIN  parties	P  ON (P.pty_id = cr.pty_id)
	                                            JOIN  check_status  cs	  ON(cs.chk_status_id = cr.chk_status_id)
                                        WHERE
	                                            cr.chk_bat_id = :P_CHK_BAT_ID ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfCheckBatId" Name="P_CHK_BAT_ID" DbType="Int32"
                                DefaultValue="0" PropertyName="value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfCheckBatId" runat="server" />
                    <asp:HiddenField ID="hfChkRegId" runat="server" />
                    <asp:HiddenField ID="hfSelChkId" runat="server" />
                    <asp:HiddenField ID="hfSelStatusID" runat="server" />
                    <asp:Button ID="btnCheckReturn" runat="server" Style="display: none" />
                </td>
            </tr>
        </table>
    </div>
    <table>
        <tr>
            <td>
                <telerik:RadWindow ID="rwCarrierCheckes" runat="server" Title="List of Carrier Check Batches"
                    Width="660px" Height="200px" VisibleStatusbar="false" Behaviors="Close,Move,Resize"
                    OnClientClose="rwCarrierCheckes_OnClientClose" Modal="true" KeepInScreenBounds="true">
                    <ContentTemplate>
                        <table id="tblCarrierChecks" runat="server">
                            <tr>
                                <td width="80px">
                                    <asp:Label ID="lblBatchId" runat="server" Text="Batch ID: "></asp:Label>
                                </td>
                                <td width="180px">
                                    <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="120px" MaxLength="10" TabIndex="1"
                                        EnabledStyle-HorizontalAlign="Right" onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td width="100px">
                                    <asp:Label ID="lblBatchname" runat="server" Text="Batch Name: "></asp:Label>
                                </td>
                                <td width="300px">
                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="90%" MaxLength="40" TabIndex="2"
                                        EnabledStyle-HorizontalAlign="Left" onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblStatus" runat="server" Text="Status: "></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbStatus" runat="server" Width="120px" TabIndex="3" MarkFirstMatch="true"
                                        Filter="StartsWith" EnableLoadOnDemand="true" AppendDataBoundItems="true" OnClientItemChecked="rcbStatus_OnClientItemChecked"
                                        DataSourceID="sdsStatus" Localization-ItemsCheckedString="Status Selected" DataTextField="chk_bat_status"
                                        DataValueField="chk_bat_status_id" CheckBoxes="true" EnabledStyle-HorizontalAlign="Left">
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblCreationDate" runat="server" Text="Creation Date:"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpCreationDate" runat="server" Width="120px" MinDate="01-01-1900"
                                        MaxDate="01-01-3000">
                                        <DateInput ID="diCreationDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="4" EnabledStyle-HorizontalAlign="Center" onkeydown="PreventBackSpaceTemp(this,event);">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:SqlDataSource ID="sdsStatus" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand=" SELECT
                                                cbs.chk_bat_status_id
	                                            , cbs.chk_bat_status
                                        FROM
	                                            check_batch_status	cbs"></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="4" align="center" valign="top" style="width: 20%">
                                    <telerik:RadButton ID="rbCheckFind" runat="server" Text="Find" AutoPostBack="false"
                                        OnClientClicked="rbCheckFind_OnClientClicked" TabIndex="5">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="4">
                                    <telerik:RadGrid ID="rgCarrierChecks" runat="server" AllowSorting="false" AllowPaging="true"
                                        EnableViewState="false" PagerStyle-AlwaysVisible="true" Width="630px" PageSize="50"
                                        PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                        <ClientSettings>
                                            <ClientEvents OnCommand="rgCarrierChecks_OnCommand" OnRowSelected="rgCarrierChecks_OnRowSelected" />
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="BatchId">
                                            <Columns>
                                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="BatchId" DataType="System.Int32" FilterControlAltText="Filter BatchId column"
                                                    HeaderText="Batch ID" ReadOnly="True" SortExpression="BatchId" UniqueName="BatchId">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="BatchName" FilterControlAltText="Filter BatchName column"
                                                    HeaderText="Batch Name" SortExpression="BatchName" UniqueName="BatchName">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="BatchStatus" DataType="System.Int32" FilterControlAltText="Filter BatchStatus column"
                                                    HeaderText="Batch Status" SortExpression="BatchStatus" UniqueName="BatchStatus">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="CreatedDate" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterControlAltText="Filter CreatedDate column" HeaderText="Creation Date" SortExpression="CreatedDate"
                                                    UniqueName="CreationDate">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="CreatedBy" DataType="System.String" FilterControlAltText="Filter CreatedBy column"
                                                    HeaderText="Created By" SortExpression="CreatedBy" UniqueName="CreatedBy">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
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
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
    </telerik:RadButton>
    <asp:HiddenField ID="hfParam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    <asp:HiddenField ID="hfLogoPath" runat="server" />
    </form>
</body>
</html>
