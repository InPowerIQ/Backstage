<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintEDASCheck.aspx.vb"
    Inherits="MailRoom_PrintEDASCheck" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPrintEDAS" runat="server">
    <telerik:RadScriptManager ID="rsmPrintEDAsCheck" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintChecks" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPrintChecks" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPrintChecks">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPrintChecks" LoadingPanelID="ralpPrintChecks" />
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
                    BindPrintCheckList();
                }

                function rcbStatus_OnClientItemChecked(sender, args) {
                    var selStatusIDs = "";                    

                    for (var item = 0; item < sender.get_checkedItems().length; item++) {
                        if (selStatusIDs == "") {
                            selStatusIDs = sender.get_checkedItems()[item].get_value();                            
                        }
                        else {
                            selStatusIDs = selStatusIDs + ',' + sender.get_checkedItems()[item].get_value();                            
                        }
                    }
                    document.getElementById("<%= hfSelStatusID.ClientID %>").value = selStatusIDs;
                }

                function rcbType_OnClientItemChecked(sender, args) {
                    var selTypeIDs = "";                    

                    for (var item = 0; item < sender.get_checkedItems().length; item++) {
                        if (selTypeIDs == "") {
                            selTypeIDs = sender.get_checkedItems()[item].get_value();                            
                        }
                        else {
                            selTypeIDs = selTypeIDs + ',' + sender.get_checkedItems()[item].get_value();                            
                        }
                    }
                    document.getElementById("<%= hfSelTypeID.ClientID %>").value = selTypeIDs;
                }

                function rgCarrierChecks_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                        BindPrintCheckList();
                        args.set_cancel(true);
                    }
                }

                function BindPrintCheckList() {

                    $find("<%= ralpPrintChecks.ClientID %>").show("<%= rgCarrierChecks.ClientID %>");

                    var filterCond = "";
                    var rgCarrierChecks = $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView();

                    if ($find("<%= rtbBatchId.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND chk_bat_id like '" + $find("<%= rtbBatchId.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbBatchName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND BatchName like '" + $find("<%= rtbBatchName.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rcbStatus.ClientID %>").get_checkedItems() != "") {
                        filterCond = filterCond + " AND chk_bat_status_id IN (" + document.getElementById("<%= hfSelStatusID.ClientID %>").value + ")";
                    }

                    if ($find("<%= rcbType.ClientID %>").get_checkedItems() != "") {
                        filterCond = filterCond + " AND chk_bat_typ_id IN (" + document.getElementById("<%= hfSelTypeID.ClientID %>").value + ")";
                    }

                    wsMailRoom.GetPrintEDAS(rgCarrierChecks.get_currentPageIndex(), rgCarrierChecks.get_pageSize(), rgCarrierChecks.get_sortExpressions().toString(), filterCond, GetPrintCheckListSuccess, GetPrintCheckListFailure);
                }

                function GetPrintCheckListSuccess(PrintCheckList) {
                    var rgCarrierChecks = $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView();

                    if (PrintCheckList.length > 0) {
                        if (PrintCheckList[0].ErrMsg == "SUCCESS") {
                            rgCarrierChecks.set_virtualItemCount(PrintCheckList[0].RowCount);
                            rgCarrierChecks.set_dataSource(PrintCheckList);
                            rgCarrierChecks.dataBind();
                        }
                        else {
                            alert(PrintCheckList[0].ErrMsg);
                        }
                    }
                    else {
                        PrintCheckListEmptyGrid();
                    }
                    $find("<%= rwCarrierCheckes.ClientID %>").set_height(document.getElementById("<%= tblCarrierChecks.ClientID %>").clientHeight + 50);
                    $find("<%= rtbBatchId.ClientID %>").focus();
                    $find("<%= ralpPrintChecks.ClientID %>").hide("<%= rgCarrierChecks.ClientID %>");
                    return false;
                }

                function GetPrintCheckListFailure(result) {
                    $find("<%= ralpPrintChecks.ClientID %>").hide("<%= rgCarrierChecks.ClientID %>");
                    alert(PrintCheckList[0].ErrMsg);
                }

                function PrintCheckListEmptyGrid() {
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwCarrierCheckes.ClientID %>").set_height(document.getElementById("<%= tblCarrierChecks.ClientID %>").clientHeight + 50);
                }

                function rcbViewOnly_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function rwCarrierCheckes_OnClientClose(sender, args) {
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().dataBind();
                }

                function imgFind_OnClientClicked(sender) {
                    $find("<%= rtbBatchId.ClientID %>").set_value("");
                    $find("<%= rtbBatchName.ClientID %>").set_value("");
                    $find("<%= rcbStatus.ClientID %>").set_text("");
                    $find("<%= rcbType.ClientID %>").set_text("");
                    var rcbStatus = $find("<%= rcbStatus.ClientID %>");
                    var itemsStatus = rcbStatus.get_checkedItems();
                    var i = 0;
                    while (i < itemsStatus.length) {
                        itemsStatus[i].uncheck();
                        i++;
                    }

                    var rcbType = $find("<%= rcbType.ClientID %>");
                    var itemsType = rcbType.get_checkedItems();
                    var i = 0;
                    while (i < itemsType.length) {
                        itemsType[i].uncheck();
                        i++;
                    }
                    document.getElementById("<%= hfSelStatusID.ClientID %>").value = "";
                    document.getElementById("<%= hfSelTypeID.ClientID %>").value = "";
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().set_currentPageIndex(0, true);
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgCarrierChecks.ClientID %>").get_masterTableView().get_sortExpressions().clear();
                    $find("<%= rwCarrierCheckes.ClientID %>").show();
                    PrintCheckListEmptyGrid();
                    return false;
                }

                function rgCarrierChecks_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfCheckBatId.ClientID %>").value = args.getDataKeyValue("chk_bat_id");
                    $find("<%= rwCarrierCheckes.ClientID %>").close();
                    document.getElementById("<%= btnCheckReturn.ClientID %>").click();
                }

                function rgCheckRegister_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (250 * 0.67) + "px";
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

                // Modified by Poorna K (11-16-2016) --- Begin
                function rbPrintChecks_OnClientClicking(sender, args) {
                    var PrintCheckvalue = "";
                    var l_ChkRegId = "";
                    var SelectCount = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems().length;

                    if (document.getElementById("<%= hfCheckBatId.ClientID %>").value == "") {
                        alert("Please select Check");
                        args.set_cancel(true);
                    }

                    else if (SelectCount == 0) {
                        alert("Please select one or more Checks");
                        args.set_cancel(true);
                    }

                    else {
                        $find("<%= ralpPrintChecks.ClientID%>").show("<%= tblprintcheck.ClientID%>");
                        PageMethods.GetCheckIsDeposit(document.getElementById("<%= hfCheckBatId.ClientID %>").value, function GetCheckIsDePositSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] == "FALSE") {
                                    var ViewValue = $find("<%= rcbViewOnly.ClientID %>").get_value();
                                    var p_action = "check";

                                    for (var Item = 0; Item < SelectCount; Item++) {
                                        l_ChkRegId = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id");
                                        if ((PrintCheckvalue != null) && (PrintCheckvalue != "")) {
                                            PrintCheckvalue += ",";
                                        }
                                        PrintCheckvalue += l_ChkRegId;
                                    }

                                    document.getElementById("<%= hfChkRegId.ClientID %>").value = PrintCheckvalue;
                                    PageMethods.print_batch(PrintCheckvalue, ViewValue, p_action, print_batchSuccess, print_batchFailure);
                                }
                            }
                            else if (result.split("|")[0] == "ERROR") {
                                $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                                alert(result.split("|")[1]);
                            }

                        }, function GetCheckIsDePositFailure(Result) {
                            $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                            alert(Result.get_message());
                        });

                    }

                    function print_batchSuccess(Result) {
                        if (Result[0] == "SUCCESS") {
                            $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().rebind();
                            if (Result[1] > 0) {                          
                                document.getElementById("<%= hfSelChkId.ClientID %>").value = Result[1];
                                call_report();
                            }
                            else {
                                $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                                alert("Printed Checks cannot be Generated");
                            }
                        }
                        else if (Result[0] == "ERROR") {
                            $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                            alert(Result[1]);
                        }                        
                    }
                    function print_batchFailure(Result) {
                        $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                        alert(Result.get_message());
                    }
                }

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbPrintChecks") >= 0 || args.get_eventTarget().indexOf("rbRePrintChecks") >= 0) {
                        args.set_enableAjax(false);
                    }
                }
                
                function rbRePrintChecks_OnClientClicking(sender, args) {
                    var PrintCheckvalue = "";
                    var l_ChkRegId = "";
                    var SelectCount = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems().length;
                    var ViewValue = $find("<%= rcbViewOnly.ClientID %>").get_value();
                    var p_action = "reprint";

                    if (document.getElementById("<%= hfCheckBatId.ClientID %>").value == "") {
                        alert("Please select Check");
                        args.set_cancel(true);
                    }

                    else if (SelectCount == 0) {
                        alert("Please select one or more Checks");
                        args.set_cancel(true);
                    }

                    else {
                        $find("<%= ralpPrintChecks.ClientID%>").show("<%= tblprintcheck.ClientID%>");
                        for (var Item = 0; Item < SelectCount; Item++) {
                            l_ChkRegId = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id");
                            if ((PrintCheckvalue != null) && (PrintCheckvalue != "")) {
                                PrintCheckvalue += ",";
                            }
                            PrintCheckvalue += l_ChkRegId;
                        }
                        document.getElementById("<%= hfChkRegId.ClientID %>").value = PrintCheckvalue;
                        PageMethods.print_batch(PrintCheckvalue, ViewValue, p_action, reprint_batchSuccess, reprint_batchFailure);
                    }

                    function reprint_batchSuccess(Result) {
                        if (Result[0] != "SUCCESS") {
                            $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                            alert(Result[1]);
                        }
                        else {
                            document.getElementById("<%= hfSelChkId.ClientID %>").value = Result[1];
                            call_report();
                        }

                    }

                    function reprint_batchFailure(Result) {
                        $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                        alert(Result.get_message());
                    }
                }

                function GetBatchIDSuccess(result) {                    
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] != "") {
                            var checkbatchid = document.getElementById("<%= hfCheckBatId.ClientID%>").value;
                            var selcheckid = document.getElementById("<%= hfSelChkId.ClientID%>").value;
                            var paramlist = "+P_CHK_BAT_ID=" + checkbatchid + "+P_REP_ACTION_TYPE=G" + "+P_REP_BATCH_ID=" + result.split("|")[1] + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + selcheckid;
                            var trdxparamlist = paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunPrintEDASCheckReport(trdxparamlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("check_edas", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("check_edas", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunPrintEDASCheckReport(trdxparamlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                        alert(result.split("|")[1]);
                    }                   
                }

                function GetBatchIDFailure(result) {
                    $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                    alert(result.get_message());                   
                }

                function call_report(sender, args) {
                    PageMethods.GetBatchID($find("<%= rtbBatchId.ClientID%>").get_value(), GetBatchIDSuccess, GetBatchIDFailure);
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                        $find("<%= rbfile.ClientID%>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPrintChecks.ClientID%>").hide("<%= tblprintcheck.ClientID%>");
                    alert(retval.get_message());
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                return oWindow;
                }

                // ---End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblprintcheck" runat="server">
            <tr>
                <td>
                    <table id="tblPrintChecks" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td align="left" style="width: 100%">
                                <telerik:RadDataForm ID="rdfCarrierChecks" runat="server" DataSourceCount="0" DataSourceID="sdsCheckBatches"
                                    DataKeyNames="chk_bat_id" Width="100%">
                                    <ValidationSettings ValidationGroup="vgtblCarrierBatch" />
                                    <ItemTemplate>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <table id="tblCarrierBatch" runat="server">
                                            <tr>
                                                <td style="width: 30px">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Check Batches" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchId" runat="server" Width="100%" Text="Batch#"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblbatchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblProcessDate" runat="server" Text="Process Through Date"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" Text='<%# Eval("chk_bat_id") %>'
                                                        ReadOnly="true" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="150px" Text='<%# Eval("batch_name") %>'
                                                        ReadOnly="true" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpBatchDate" runat="server" AutoPostBack="false" Width="100px" Enabled="false"
                                                        DbSelectedDate='<%# Eval("batch_date") %>'>
                                                        <DateInput ID="diBatchdate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" Text='<%# Eval("chk_bat_status") %>'
                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadDatePicker ID="rdpProcessDate" runat="server" AutoPostBack="false" Width="100px" Enabled="false"
                                                        DbSelectedDate='<%# Eval("process_through_date") %>'>
                                                        <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                                                            DisplayDateFormat="MM-dd-yyyy" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <EmptyDataTemplate>
                                        <table id="tblCarrierBatch" runat="server">
                                            <tr>
                                                <td style="width: 30px">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Check Batches" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchId" runat="server" Width="100%" Text="Batch#"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblbatchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblProcessDate" runat="server" Text="Process Through Date"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" ReadOnly="true" Width="150px"
                                                        TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px">
                                                        <DateInput ID="diBatchdate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbStatus" runat="server" ReadOnly="true" Width="150px" TabIndex="4"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="100px">
                                                        <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                    <InsertItemTemplate>
                                        <table id="tblCarrierBatch" runat="server" width="100%" cellpadding="0">
                                            <tr>
                                                <td style="width: 30px">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Check Batches" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchId" runat="server" Width="100%" Text="Batch#"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblbatchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblProcessDate" runat="server" Text="Process Through Date"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" Text='<%# Eval("chk_bat_id") %>'
                                                        ReadOnly="true" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="150px" Text='<%# Eval("batch_name") %>'
                                                        ReadOnly="true" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpBatchDate" runat="server" AutoPostBack="false" Width="100px"
                                                        DbSelectedDate='<%# Eval("batch_date") %>'>
                                                        <DateInput ID="diBatchdate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" Text='<%# Eval("chk_bat_status") %>'
                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 155px">
                                                    <telerik:RadDatePicker ID="rdpProcessDate" runat="server" AutoPostBack="false" Width="100px"
                                                        DbSelectedDate='<%# Eval("process_through_date") %>'>
                                                        <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                                                            DisplayDateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                        </table>
                                    </InsertItemTemplate>
                                </telerik:RadDataForm>
                                <asp:SqlDataSource ID="sdsCheckBatches" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                          cb.chk_bat_id                                       chk_bat_id
	                                        , cb.batch_name                                       batch_name
	                                        , TO_CHAR(cb.batch_date, 'MM-DD-RRRR')                batch_date
	                                        , cbs.chk_bat_status                                  chk_bat_status
	                                        , TO_CHAR(cb.process_through_date, 'MM-DD-RRRR')      process_through_date
                                         FROM
	                                        check_batches cb 
	                                        JOIN check_batch_status cbs ON(cbs.chk_bat_status_id = cb.chk_bat_status_id)
                                        WHERE
	                                        cb.recipient_type='EDAS' AND cb.chk_bat_id=:P_CHK_BAT_ID">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfCheckBatId" Name="P_CHK_BAT_ID" DbType="Int32"
                                            PropertyName="value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table id="tblCarrierBatch" runat="server">
                                    <tr>
                                        <td style="width: 30px">
                                        </td>
                                        <td>
                                            <asp:Label ID="lblView" runat="server" Text="View Only"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblCheckCount" runat="server" Text="Check Count"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblBatchTotal" runat="server" Text="Batch Total"></asp:Label>
                                        </td>
                                        <td>
                                        </td>
                                        <td>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                        </td>
                                        <td style="width: 155px">
                                            <telerik:RadComboBox ID="rcbViewOnly" runat="server" HighlightTemplatedItems="true"
                                                Filter="StartsWith" OnClientKeyPressing="rcbViewOnly_OnClientKeyPressing" TabIndex="7"
                                                MarkFirstMatch="true" Width="150px" EmptyMessage="Select" AppendDataBoundItems="true"
                                                AutoPostBack="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="New Checks" Value="NEW" />
                                                    <telerik:RadComboBoxItem Text="Re-Issue Checks" Value="RE-ISSUE" />
                                                    <telerik:RadComboBoxItem Text="Printed Checks" Value="PRINTED" />
                                                    <telerik:RadComboBoxItem Text="Void Checks" Value="VOID" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 155px">
                                            <telerik:RadNumericTextBox ID="rtbCheckCount" runat="server" ReadOnly="true" Type="Number"
                                                Width="150px" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="0"
                                                EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="8" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbTotal" runat="server" ReadOnly="true" Width="85%"
                                                EnabledStyle-HorizontalAlign="Right" TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbPrintChecks" runat="server" TabIndex="10" AutoPostBack="false"
                                                OnClientClicking="rbPrintChecks_OnClientClicking" Text="Print Checks" ToolTip="Enter Value for Print Checks">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbRePrintChecks" runat="server" TabIndex="11" AutoPostBack="false"
                                                 Text="Reprint Checks" OnClientClicking="rbRePrintChecks_OnClientClicking" ToolTip="Enter Value for Reprint Checks">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCheckRegister" runat="server" DataSourceID="sdsCheckRegister"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowMultiRowSelection="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" FrozenColumnsCount="5" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgCheckRegister_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="chk_reg_id,BatchTotal"
                                        ClientDataKeyNames="chk_reg_id" DataSourceID="sdsCheckRegister" CommandItemDisplay="Top">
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
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="chk_reg_id" DataType="System.Int32" FilterControlAltText="Filter chk_reg_id column"
                                                HeaderText="chk_reg_id" ReadOnly="True" SortExpression="CHK_REG_ID" UniqueName="chk_reg_id"
                                                Visible="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.String" FilterControlAltText="Filter fid_ssn column"
                                                HeaderText="TIN/SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RecipientName" DataType="System.String" FilterControlAltText="Filter RecipientName column"
                                                HeaderText="Carrier Name" SortExpression="RecipientName" UniqueName="RecipientName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="320px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="320px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_number" DataType="System.Decimal" FilterControlAltText="Filter chk_number column"
                                                HeaderText="Check No" SortExpression="chk_number" UniqueName="chk_number">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_date" DataType="System.DateTime" FilterControlAltText="Filter chk_date column"
                                                HeaderText="Date" SortExpression="CHK_DATE" UniqueName="chk_date">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount_chk" DataType="System.Decimal" FilterControlAltText="Filter amount_chk column"
                                                HeaderText="Check Amount" SortExpression="amount_chk" UniqueName="amount_chk"
                                                DataFormatString="{0:n2}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_status" DataType="System.String" FilterControlAltText="Filter chk_status column"
                                                HeaderText="Status" SortExpression="chk_status" UniqueName="chk_status">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReprintCount" DataType="System.Int32" FilterControlAltText="Filter ReprintCount column"
                                                HeaderText="Reprints" SortExpression="ReprintCount" UniqueName="ReprintCount">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount_dep" DataType="System.Decimal" FilterControlAltText="Filter amount_dep column"
                                                HeaderText="Deposit Amount" SortExpression="amount_dep" UniqueName="amount_dep"
                                                DataFormatString="{0:n2}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount_void" DataType="System.Decimal" FilterControlAltText="Filter amount_void column"
                                                HeaderText="Amount Voided" SortExpression="amount_void" UniqueName="amount_void"
                                                DataFormatString="{0:n2}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                HeaderText="Memo" SortExpression="memo" UniqueName="MEMO">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsCheckRegister" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                          cr.chk_reg_id         
	                                        , cr.chk_number                                                chk_number  
                                            , cr.chk_bat_id                                                chk_bat_id         
	                                        , TO_CHAR(cr.chk_date, 'MM-DD-RRRR')                           chk_date
	                                        , cr.chk_reg_type                                              chk_reg_type
	                                        , TRIM(TO_CHAR(NVL(cr.amount_chk, 0), '9,999,999.99'))         amount_chk 
	                                        , TRIM(TO_CHAR(NVL(cr.amount_dep, 0), '9,999,999.99'))         amount_dep
	                                        , TRIM(TO_CHAR(NVL(cr.amount_void, 0), '9,999,999.99'))        amount_void
	                                        , cr.memo                                                      memo
	                                        , P.fid_ssn                                                    fid_ssn
	                                        , cs.chk_status                                                chk_status
	                                        , substr(pty_pkg.get_pty_name(cr.Pty_id),1, 255)	           RecipientName
	                                        , chk_pkg.get_reprint_count(cr.chk_reg_id)	                   ReprintCount
                                            , sum(cr.amount_chk)  OVER()                                   BatchTotal
                                       FROM
	                                        check_register	    cr
	                                        JOIN  parties	    P     ON (P.pty_id = cr.pty_id)
	                                        JOIN  check_status  cs	  ON (cs.chk_status_id = cr.chk_status_id)
                                        WHERE
	                                         cr.chk_bat_id = :P_CHK_BAT_ID">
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
                                <asp:HiddenField ID="hfSelTypeID" runat="server" />
                                <asp:Button ID="btnCheckReturn" runat="server" Style="display: none" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwCarrierCheckes" runat="server" Title="List of EDAS Checks"
                                    Width="660px" Height="220px" VisibleStatusbar="false" Behaviors="Close,Move,Resize"
                                    OnClientClose="rwCarrierCheckes_OnClientClose" Modal="true" KeepInScreenBounds="true">
                                    <ContentTemplate>
                                        <table id="tblCarrierChecks" runat="server">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblBatchId" runat="server" Text="Batch Id: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="145px" TabIndex="1">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBatchname" runat="server" Text="Batch Name: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="150px" TabIndex="2">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" Width="145px" EmptyMessage="" CheckBoxes="true" Filter="StartsWith" EnableLoadOnDemand="true" AppendDataBoundItems="false"
                                                        TabIndex="3" MarkFirstMatch="true" DataSourceID="sdsStatus" DataValueField="chk_bat_status_id" DataTextField="chk_bat_status" OnClientItemChecked="rcbStatus_OnClientItemChecked"
                                                        Localization-ItemsCheckedString="Status Selected">
                                                    </telerik:RadComboBox>
                                                    <asp:SqlDataSource ID="sdsStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                        chk_bat_status_id
                                                        , chk_bat_status
                                                    FROM
	                                                    check_batch_status
                                                    ORDER BY
                                                        chk_bat_status">
                                </asp:SqlDataSource>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblTypeCode" runat="server" Text="Type: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbType" runat="server" Width="150px" EmptyMessage="" TabIndex="4" MarkFirstMatch="true" DataSourceID="sdsTypes" AppendDataBoundItems="false"
                                                        DataTextField="chk_bat_typ_code" DataValueField="chk_bat_typ_id" CheckBoxes="true" Filter="StartsWith" EnableLoadOnDemand="true" OnClientItemChecked="rcbType_OnClientItemChecked"
                                                        Localization-ItemsCheckedString="Types Selected">
                                                    </telerik:RadComboBox>
                                                     <asp:SqlDataSource ID="sdsTypes" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                        chk_bat_typ_id
                                                        , chk_bat_typ_code
                                                    FROM
	                                                    check_batch_types
                                                    ORDER BY
                                                        chk_bat_typ_code">
                                </asp:SqlDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="4" align="center">
                                                    <telerik:RadButton ID="rbCheckFind" runat="server" Text="Find" AutoPostBack="false"
                                                        OnClientClicked="rbCheckFind_OnClientClicked" TabIndex="5">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="4">
                                                    <telerik:RadGrid ID="rgCarrierChecks" runat="server" AllowSorting="true" AllowPaging="true"
                                                        Width="630px" PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                                        <ClientSettings>
                                                            <ClientEvents OnCommand="rgCarrierChecks_OnCommand" OnRowSelected="rgCarrierChecks_OnRowSelected" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="chk_bat_id">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="chk_bat_id" DataType="System.Int32" FilterControlAltText="Filter chk_bat_id column"
                                                                    HeaderText="Batch Id" ReadOnly="True" SortExpression="chk_bat_id" UniqueName="chk_bat_id">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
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
                                                                    FilterControlAltText="Filter CreatedDate column" HeaderText="Creation Date" SortExpression="CreationDate"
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
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
