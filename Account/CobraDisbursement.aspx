<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraDisbursement.aspx.vb"
    Inherits="Account_CobraDisbursement" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCbrDisbursement" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpCbrDisbursement" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmCbrDisbursement" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramCbrDisbursement" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCbrDisbursement">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCbrDisbursement" LoadingPanelID="ralpCbrDisbursement" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
        <script type="text/javascript">
            var indexChangedFlag = "N";
            var browserWinHeight;
            var CurrentDate = "";

            // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
            wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                CurrentDate = retDate;
            }, function GetServerCurrentDateFailure(retVal) {
                alert(retVal.get_message());
            });


            function imgFind_OnClientClick(sender) {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                else {
                    ucSearchGroup("", "N");
                    return false;
                }
            }

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById('<%= hfGrpID.ClientID %>').value = GrpID;
                $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                document.getElementById("<%=btnClick.ClientID %>").click();
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }

            function rcbGroup_OnClientDropDownOpened(sender, args) {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false) {
                        sender.hideDropDown();
                        return false;
                    }
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var rtbName = $find("<%= rtbGrpName.ClientID %>");
                rtbName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                document.getElementById("<%=btnClick.ClientID %>").click();

            }

            function Resizewindow() {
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
            }

            // For Checks Tab
            function rgChecks_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.7;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgStatementDate_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = 250;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

            }

            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                    args.set_enableAjax(false);
                }
            }

            function imgFindStmtDate_OnClientClick(sender) {
                $find("<%=rwStmtDate.ClientID %>").set_title("Statement Date");
                $find("<%= rdpStmtDate.ClientID%>").set_selectedDate("");
                $find("<%= rgStatementDate.ClientID%>").clearSelectedItems();
                $find("<%=rwStmtDate.ClientID %>").show();
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().dataBind();
                $find("<%=rwStmtDate.ClientID %>").set_height(200);
                rgStatementDate_OnGridCreated($find("<%= rgStatementDate.ClientID %>"), '');
            }

            function rgStatementDate_OnCommand(sender, args) {
                BindGrid();
                args.set_cancel(true);
            }

            function EmptyGrid() {
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgStatementDate.ClientID %>").get_masterTableView().dataBind();
                $find("<%=rwStmtDate.ClientID %>").set_height(200);
                rgStatementDate_OnGridCreated($find("<%= rgStatementDate.ClientID %>"), '');
                $find("<%= rdpStmtDate.ClientID%>").get_dateInput().focus();
            }

            function BindGrid() {
                $find("<%=ralpCbrDisbursement.ClientID %>").show("<%=rgStatementDate.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgStatementDate.ClientID%>").get_masterTableView();
                if ($find("<%= rdpStmtDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND statement_date  = '" + $find("<%= rdpStmtDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }
                PageMethods.GetStmtDate(masterTableView.get_sortExpressions().toString(), filterCond, GetStmtDateSuccess, GetStmtDateFailure);
                $find("<%=ralpCbrDisbursement.ClientID %>").hide("<%=rgStatementDate.ClientID %>");
            }

            function GetStmtDateSuccess(StmtDate) {
                var rgStatementDate = $find("<%= rgStatementDate.ClientID%>").get_masterTableView();

                if (StmtDate.length > 0) {
                    if (StmtDate[0].ErrMsg == "SUCCESS") {
                        rgStatementDate.set_dataSource(StmtDate)
                        rgStatementDate.dataBind();
                        rgStatementDate_OnGridCreated($find("<%= rgStatementDate.ClientID %>"), '');
                    }
                    else {
                        alert(StmtDate[0].ErrMsg);
                    }
                }
                else {
                    $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%=rgStatementDate.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%=rgStatementDate.ClientID %>").get_masterTableView().dataBind();
                    rgStatementDate_OnGridCreated($find("<%= rgStatementDate.ClientID %>"), '');
                    $find("<%= rdpStmtDate.ClientID%>").get_dateInput().focus();
                }
                $find("<%=rwStmtDate.ClientID %>").show();
                $find("<%= rwStmtDate.ClientID %>").set_height(document.getElementById("<%= tblStmtDateList.ClientID %>").clientHeight + 50);
                $find("<%= ralpCbrDisbursement.ClientID %>").hide("<%= rgStatementDate.ClientID %>");
            }

            function GetStmtDateFailure(result) {
                alert(result.get_message());
            }

            function rgStatementDate_OnRowSelected(sender, args) {
                document.getElementById("<%=hfStmtDate.ClientID %>").value = args.get_item().get_dataItem()["StmtDate"];
                $find("<%=rtbStmtDate.ClientID%>").set_value(args.get_item().get_dataItem()["StatementDate"]);
                $find("<%=rwStmtDate.ClientID %>").close();
            }

            function rbFind_OnClientClicked(sender, args) {
                $find("<%= ralpCbrDisbursement.ClientID %>").show("<%= rgStatementDate.ClientID %>");
                BindGrid();
            }

            function rbGetPayments_OnClientClicking(sender, args) {
                var tday = CurrentDate.format("yyyy-MM-dd");
                var proc_thr_date = $find("<%= rdpProcessDate.ClientID%>").get_selectedDate();
                if (proc_thr_date != null) {
                    var process_thr_date = proc_thr_date.format("yyyy-MM-dd");
                }
                if ($find("<%=rtbStmtDate.ClientID %>").get_value() == "" && $find("<%= rdpProcessDate.ClientID%>").get_selectedDate() == null) {
                    alert("Please enter the Process Through Date");
                    $find("<%=rgChecks.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%=rgChecks.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%=rgChecks.ClientID %>").get_masterTableView().dataBind();
                    rgChecks_OnGridCreated($find("<%= rgChecks.ClientID %>"), '');
                    args.set_cancel(true);
                }

                else if (document.getElementById("<%=hfStmtDate.ClientID %>").value != "") {
                    sender.click();
                }
                else if (proc_thr_date == null) {
                    alert("Please enter the Process Through Date");
                    args.set_cancel(true);
                }
                else if (process_thr_date > tday) {
                    alert("Please check the Process Through Date");
                    args.set_cancel(true);
                }
                else {
                    sender.click();
                }
            }

            function rbViewReimb_OnClientClicking(sender, args) {
                var stmtDate = "";
                var lastDayOfMonth, param;

                var tday = CurrentDate.format("yyyy-MM-dd");
                var proc_thr_date = $find("<%= rdpProcessDate.ClientID%>").get_selectedDate();
                if (proc_thr_date != null) {
                    var process_thr_date = $find("<%= rdpProcessDate.ClientID%>").get_selectedDate().format("yyyy-MM-dd");
                }
                if ($find("<%=rtbStmtDate.ClientID %>").get_value() == "" && $find("<%= rdpProcessDate.ClientID%>").get_selectedDate() == null) {
                    alert("Please enter the Process Through Date");
                    return false;
                }
                else if (document.getElementById("<%=hfStmtDate.ClientID %>").value != "") {
                    stmtDate = $find("<%= rtbStmtDate.ClientID %>").get_value();
                }
                else if (proc_thr_date == null) {
                    alert("Please enter the Process Through Date");
                    return false;
                }
                else if ($find("rdpProcessDate").get_selectedDate() > tday) {
                    alert("Please check the Process Through Date");
                    return false;
                }

                if (stmtDate != "") {
                    var month = new Date(stmtDate).format("MM");
                    var year = new Date(stmtDate).format("yyyy");
                    lastDayOfMonth = new Date(year, month, 0).format("MM-dd-yyyy");
                    param = "+P_STATUS=CHECK+P_STMT_FROM_DATE=" + stmtDate + "+P_STMT_TO_DATE=" + lastDayOfMonth;
                }
                else {
                    var month = new Date(proc_thr_date).format("MM");
                    var year = new Date(proc_thr_date).format("yyyy");
                    var day = new Date(proc_thr_date).format("dd");
                    proc_thr_date = new Date(month + "-" + (parseInt(day) + 1) + "-" + year);

                    month = new Date(proc_thr_date).format("MM");
                    year = new Date(proc_thr_date).format("yyyy");
                    day = new Date(proc_thr_date).format("dd");

                    if (month == 12)
                        stmtDate = new Date(1 + "-" + day + "-" + (parseInt(year) + 1));
                    else
                        stmtDate = new Date(parseInt(month) + 1 + "-" + day + "-" + year);

                    var ldMonth = new Date(stmtDate).format("MM");
                    var ldYear = new Date(stmtDate).format("yyyy");
                    lastDayOfMonth = new Date(ldYear, ldMonth, 0).format("MM-dd-yyyy");
                    param = "+P_STATUS=CHECK+P_STMT_FROM_DATE=" + stmtDate.format("MM-dd-yyyy") + "+P_STMT_TO_DATE=" + lastDayOfMonth;
                }
                $find("<%= ralpCbrDisbursement.ClientID %>").show("<%= tblChecks.ClientID %>");
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnology and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLen = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLen; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCobraDisbursementReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("cobra_reimb_detail", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("cobra_reimb_detail", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunCobraDisbursementReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    //changed by madan on 12-31-19 to show the error message directly
                    alert(retVal[1]);
                }
                $find("<%= ralpCbrDisbursement.ClientID %>").hide("<%= tblChecks.ClientID %>");
            }

            function GetReportFileNameFailure(result) {
                $find("<%= ralpCbrDisbursement.ClientID %>").hide("<%= tblChecks.ClientID %>");
                alert(result.get_message());
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            // For Reconciliation Tab
            function rgReconciliation_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 300;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 1.2;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgReconciliation_OnCommand(sender, args) {
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                    var grid = $find("<%= rgReconciliation.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?"))
                            args.set_cancel(true);
                    }
                }
            }

            function OnClientDropDownOpening(sender, args) {
                indexChangedFlag = "Y";
            }

            function OnClientDropDownClosing(sender, args) {
                indexChangedFlag = "N";
            }

            function rcbStatus_OnClientSelectedIndexChanging(sender, args) {
                if (indexChangedFlag == "Y") {
                    if (args.get_item().get_text() == 'NEW') {
                        alert("User can not change to NEW Status");
                        args.set_cancel(true);
                    }
                    else if (args.get_item().get_text() == 'CHECK' && document.getElementById("<%=hfBillHdrID.ClientID %>").value != "") {
                        alert("There is a approved bill. User can not change to CHECK Status");
                        args.set_cancel(true);
                    }
                    else if (args.get_item().get_text() == 'CREDITED' && document.getElementById("<%=hfBillHdrID.ClientID %>").value == "") {
                        alert("There is no Bill. User can not change to CREDITED Status");
                        args.set_cancel(true);
                    }
                    else if (args.get_item().get_text() == 'VOID' && document.getElementById("<%=hfBillHdrID.ClientID %>").value != "") {
                        PageMethods.GetBillCount(document.getElementById("<%=hfBillHdrID.ClientID %>").value, GetBillCountSuccess, GetBillCountFailure);
                        return false;
                    }
                }
            }

            function GetBillCountSuccess(retval) {
                if (retval != "SUCCESS") {
                    alert(retval);
                    return false;
                }
            }

            function GetBillCountFailure(retval) {
                alert(retval.get_message());
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rgReconciliation_OnBatchEditOpening(sender, args) {
                if (args.get_columnUniqueName() != "Status") {
                    args.set_cancel(true);
                }
            }

            function rgReconciliation_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "Status") {
                    var MasterTableView = sender.get_masterTableView();
                    document.getElementById("<%=hfBillHdrID.ClientID %>").value = MasterTableView.get_dataItems()[0].getDataKeyValue("BillNum");
                }
            }

            function ibSaveChanges_OnClientClick() {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("No Changes to save.");
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                return false;
            }

            function imgRefresh_OnClientClick() {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
            }

            function ibCancelChanges_OnClientClick() {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                return false;
            }

            function showHideClearFilter_OnClientClick(sender) {
                var grid = $find("<%= rgReconciliation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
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
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            //Added by Balkis 03-jan-2018 - To restrict binding of records with old statement date.
            function rdpProcessDate_OnValueChanged(sender, args) {
                if ($find("<%= rtbStmtDate.ClientID %>").get_value() == "") {
                    document.getElementById("<%= hfStmtDate.ClientID %>").value = "";
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblCbrDisbursement" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadTabStrip ID="rtsCbrDisbursement" runat="server" SelectedIndex="0" MultiPageID="rmpCbrDisbursement"
                    Width="100%">
                    <Tabs>
                        <telerik:RadTab Text="Checks" Value="Checks" PageViewID="rpvChecks" runat="server"
                            Selected="true">
                        </telerik:RadTab>
                        <telerik:RadTab Text="Reconciliation" Value="Reconciliation" PageViewID="rpvReconciliation"
                            runat="server">
                        </telerik:RadTab>
                    </Tabs>
                </telerik:RadTabStrip>
                <telerik:RadMultiPage ID="rmpCbrDisbursement" runat="server" SelectedIndex="0" Width="100%">
                    <telerik:RadPageView ID="rpvChecks" runat="server" Width="100%">
                        <table id="tblChecks" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblStatementDate" runat="server" Text="Statement Date"></asp:Label>
                                            </td>
                                            <td style="padding-left: 12px">
                                                <asp:ImageButton ID="imgFindStmtDate" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Date" OnClientClick="return imgFindStmtDate_OnClientClick(this);" />
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbStmtDate" runat="server" Width="100px" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblProcessDate" runat="server" Text="Process Through Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="100px">
                                                    <DateInput ID="diProcessDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnValueChanged="rdpProcessDate_OnValueChanged">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbGetPayments" runat="server" TabIndex="2" Text="Get Payments"
                                                    ToolTip="Get Payments" OnClientClicking="rbGetPayments_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                    <table runat="server" width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgChecks" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="True"
                                                    GroupingSettings-CaseSensitive="false" Width="100%" AllowPaging="True" PagerStyle-AlwaysVisible="true"
                                                    PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageButtonCount="15" GroupPanelPosition="Top"
                                                    ResolvedRenderMode="Classic">
                                                    <GroupingSettings CaseSensitive="false" />
                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" SaveScrollPosition="true" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                                        <ClientEvents OnGridCreated="rgChecks_OnGridCreated" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="True">
                                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                                        <PagerStyle AlwaysVisible="True" />
                                                        <CommandItemTemplate>
                                                            <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                                <tr>
                                                                    <td width="100%">
                                                                        <asp:Label ID="lblQueryFlxReceipts" runat="server" Text="Checks"></asp:Label>
                                                                    </td>
                                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="80%" style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkQueShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgQueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <NoRecordsTemplate>
                                                            No records to Display.
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="GrpNum" DataType="System.String" FilterControlAltText="Filter GrpNum column"
                                                                AutoPostBackOnFilter="true" HeaderText="Group #" SortExpression="GrpNum" UniqueName="GrpNum"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="SSN" DataType="System.String" FilterControlAltText="Filter SSN column"
                                                                AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="SSN" UniqueName="SSN"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="MemberID" DataType="System.String" FilterControlAltText="Filter MemberID column"
                                                             AutoPostBackOnFilter="true" HeaderText="Member ID" SortExpression="MemberID" UniqueName="MemberID"
                                                              CurrentFilterFunction="StartsWith"  FilterControlWidth="70%">
                                                              <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                              <ItemStyle Width="150px"  HorizontalAlign="Left" VerticalAlign="Top" />
                                                              </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="LastName" FilterControlAltText="Filter LastName column"
                                                                AutoPostBackOnFilter="true" HeaderText="Last Name" SortExpression="LastName"
                                                                UniqueName="LastName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter FirstName column"
                                                                AutoPostBackOnFilter="true" HeaderText="First Name" SortExpression="FirstName"
                                                                UniqueName="FirstName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ReimbAmt" FilterControlAltText="Filter ReimbAmt column"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Reimb Amt"
                                                                FilterControlWidth="70%" SortExpression="ReimbAmt" UniqueName="ReimbAmt" DataFormatString="{0:n}">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Location" DataType="System.String" FilterControlAltText="Filter Location column"
                                                                AutoPostBackOnFilter="true" HeaderText="Location" SortExpression="Location" UniqueName="Location"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="BillDate" FilterControlAltText="Filter BillDate column"
                                                                CurrentFilterFunction="EqualTo" HeaderText="Bill Date" SortExpression="BillDate"
                                                                UniqueName="BillDate" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                                                                FilterControlWidth="70%">
                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Status" DataType="System.String" FilterControlAltText="Filter Status column"
                                                                AutoPostBackOnFilter="true" HeaderText="Status" SortExpression="Status" UniqueName="Status"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                                AutoPostBackOnFilter="true" HeaderText="Group Name" SortExpression="GrpName"
                                                                UniqueName="GrpName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                    <HeaderStyle Font-Bold="True" />
                                                    <PagerStyle AlwaysVisible="True" PageButtonCount="15" />
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsChecks" runat="server" ProviderName="System.Data.OracleClient">
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr align="right">
                                <td>
                                    <telerik:RadButton ID="rbViewReimb" runat="server" Text="View Reimburement" OnClientClicking="rbViewReimb_OnClientClicking"
                                        AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr align="center">
                                <td>
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="rpvReconciliation" runat="server">
                        <table id="tblReconciliation" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="padding-left: 12px">
                                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                                            </td>
                                            <td style="padding-left: 10px">
                                                <asp:Label ID="lblSetUpGrp" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                            </td>
                                            <td style="padding-left: 30px">
                                                <asp:Label ID="lblSetUpName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table runat="server" width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgReconciliation" runat="server" HeaderStyle-Font-Bold="true"
                                                    AllowAutomaticUpdates="true" AllowSorting="True" AllowFilteringByColumn="false"
                                                    GroupingSettings-CaseSensitive="false" Width="100%">
                                                    <GroupingSettings CaseSensitive="false" />
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                        <ClientEvents OnGridCreated="rgReconciliation_OnGridCreated" OnBatchEditOpening="rgReconciliation_OnBatchEditOpening"
                                                            OnBatchEditOpened="rgReconciliation_OnBatchEditOpened" OnCommand="rgReconciliation_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                        AllowMultiColumnSorting="true" DataKeyNames="CbrRctAllID" ClientDataKeyNames="CbrRctAllID,BillNum">
                                                        <BatchEditingSettings EditType="Row" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                            OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                            OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 94%;">
                                                                        <asp:LinkButton ID="lnkCBRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkCBRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No records to Display.
                                                            </center>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="CbrRctAllID" FilterControlAltText="Filter CbrRctAllID column"
                                                                HeaderText="CbrRctAllID" UniqueName="CbrRctAllID" Display="false">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="SSN" DataType="System.String" FilterControlAltText="Filter SSN column"
                                                                AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="SSN" UniqueName="SSN"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="MemberID" DataType="System.String" FilterControlAltText="Filter MemberID column"
                                                             AutoPostBackOnFilter="true" HeaderText="Member ID" SortExpression="MemberID" UniqueName="MemberID"
                                                              CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                              <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                              <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                              </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter FirstName column"
                                                                AutoPostBackOnFilter="true" HeaderText="First Name" SortExpression="FirstName"
                                                                UniqueName="FirstName" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                                AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="Name" UniqueName="Name"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridDateTimeColumn DataField="StatementDate" HeaderText="Statement Date"
                                                                DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="150px"
                                                                DataType="System.DateTime" PickerType="DatePicker" SortExpression="StatementDate"
                                                                FilterDateFormat="MM-dd-yyyy" UniqueName="StatementDate" ItemStyle-HorizontalAlign="Center"
                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo"
                                                                AndCurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridDateTimeColumn DataField="BilledFor" HeaderText="Billed For" DataFormatString="{0:MM-dd-yyyy}"
                                                                FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                                PickerType="DatePicker" SortExpression="BilledFor" FilterDateFormat="MM-dd-yyyy"
                                                                UniqueName="BilledFor" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                                AutoPostBackOnFilter="true">
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridTemplateColumn DataField="Status" FilterControlAltText="Filter Status column"
                                                                AutoPostBackOnFilter="true" HeaderText="Status" UniqueName="Status" FilterControlWidth="70%"
                                                                SortExpression="Status" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbFStatus" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Status").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="FilterStatusIndexChanged" Width="120px" MarkFirstMatch="true"
                                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                                            <telerik:RadComboBoxItem Text="CREDITED" Value="CREDITED" />
                                                                            <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" />
                                                                            <telerik:RadComboBoxItem Text="REFUND" Value="REFUND" />
                                                                            <telerik:RadComboBoxItem Text="RECONCILED" Value="RECONCILED" />
                                                                            <telerik:RadComboBoxItem Text="VOID" Value="VOID" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbPayerType" runat="server">
                                                                        <script type="text/javascript">
                                                                            function FilterStatusIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("Status", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("Status", args.get_item().get_value(), "EqualTo");


                                                                            }

                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" EmptyMessage="Select" Width="85px"
                                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                        SelectedValue='<%# Bind("Status") %>' ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanging="rcbStatus_OnClientSelectedIndexChanging"
                                                                        OnClientDropDownClosing="OnClientDropDownClosing" OnClientDropDownOpening="OnClientDropDownOpening">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" runat="server" />
                                                                            <telerik:RadComboBoxItem Text="CREDITED" Value="CREDITED" runat="server" />
                                                                            <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" runat="server" />
                                                                            <telerik:RadComboBoxItem Text="REFUND" Value="REFUND" runat="server" />
                                                                            <telerik:RadComboBoxItem Text="RECONCILED" Value="RECONCILED" runat="server" />
                                                                            <telerik:RadComboBoxItem Text="VOID" Value="VOID" runat="server" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <asp:HiddenField ID="hfItemIndex" runat="server" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("Status") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn DataField="DisbursedAmt" FilterControlAltText="Filter DisbursedAmt column"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Disbursed Amt"
                                                                FilterControlWidth="70%" SortExpression="DisbursedAmt" UniqueName="DisbursedAmt"
                                                                DataFormatString="{0:n}">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="AdminAmt" FilterControlAltText="Filter AdminAmt column"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Admin Amt"
                                                                FilterControlWidth="70%" SortExpression="AdminAmt" UniqueName="AdminAmt" DataFormatString="{0:n}">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                                FilterControlWidth="70%" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridTemplateColumn DataField="AdjFlag" FilterControlAltText="Filter AdjFlag column"
                                                                HeaderText="Adj Flag" SortExpression="AdjFlag" UniqueName="AdjFlag" AllowFiltering="true"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbAdjFlag" runat="server" Style="text-align: center;" Width="40px"
                                                                        TabIndex="1" Checked='<%# IIF(Eval("AdjFlag")="Y","True","False") %>' />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbAdjFlag" runat="server" Width="40px" Checked='<%# If(Eval("AdjFlag") Is DBNull.Value, "True", IIF(Eval("AdjFlag")="Y","True","False")) %>'
                                                                        Enabled="false" />
                                                                </ItemTemplate>
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbAdjFlag" runat="server" MaxLength="5" Filter="StartsWith"
                                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AdjFlag").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbAdjFlag_OnClientSelectedIndexChanged" Width="80px">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbAdjFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbAdjFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("AdjFlag", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("AdjFlag", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="True" />
                                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="top" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="BillNum" DataType="System.String" FilterControlAltText="Filter BillNum column"
                                                                AutoPostBackOnFilter="true" HeaderText="Bill Num" SortExpression="BillNum" UniqueName="BillNum"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblBillNum" runat="server" Text='<%# Eval("BillNum") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn DataField="DocNum" DataType="System.String" FilterControlAltText="Filter DocNum column"
                                                                AutoPostBackOnFilter="true" HeaderText="Doc Num" SortExpression="DocNum" UniqueName="DocNum"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="GrpNum" DataType="System.String" FilterControlAltText="Filter GrpNum column"
                                                                AutoPostBackOnFilter="true" HeaderText="Group" SortExpression="GrpNum" UniqueName="GrpNum"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Location" DataType="System.String" FilterControlAltText="Filter Location column"
                                                                AutoPostBackOnFilter="true" HeaderText="Location" SortExpression="Location" UniqueName="Location"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                                AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="GrpName" UniqueName="GrpName"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:SqlDataSource ID="sdsCbrReconciliation" runat="server" ProviderName="System.Data.OracleClient">
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                </telerik:RadMultiPage>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnClick" runat="server" Text="" Style="display: none" />
                <asp:HiddenField ID="hfGrpID" runat="server" />
                <asp:HiddenField ID="hfStmtDate" runat="server" />
                <asp:HiddenField ID="hfBillHdrID" runat="server" />
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            </td>
        </tr>
    </table>
    <telerik:RadWindow runat="server" ID="rwStmtDate" Title="Statement Date" VisibleStatusbar="false"
        Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
        Width="300px" Height="300px" KeepInScreenBounds="true">
        <ContentTemplate>
            <table id="tblStmtDateList" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblStmtDate" runat="server" Text="Statement Date">
                        </asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpStmtDate" runat="server" Width="100px">
                            <DateInput ID="diStmtDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td align="center" colspan="6">
                        <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="2"
                            OnClientClicked="rbFind_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="6">
                        <telerik:RadGrid ID="rgStatementDate" runat="server" CellSpacing="-1" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="250px">
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="rgStatementDate_OnGridCreated" OnCommand="rgStatementDate_OnCommand"
                                    OnRowSelected="rgStatementDate_OnRowSelected" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="CbrRctAllocID">
                                <NoRecordsTemplate>
                                    <center>
                                        No records to display.</center>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn>
                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="CbrRctAllocID" FilterControlAltText="Filter CbrRctAllocID column"
                                        SortExpression="CbrRctAllocID" UniqueName="CbrRctAllocID" HeaderStyle-Width="0px"
                                        ItemStyle-Width="0px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="StmtDate" FilterControlAltText="Filter StmtDate column"
                                        HeaderText="Statement Date" SortExpression="StmtDate" UniqueName="StmtDate" DataFormatString="{0:dd-MMM-yyyy}">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="StmtDate" FilterControlAltText="Filter StmtDate column"
                                        HeaderText="Statement Date" SortExpression="HiddenStmtDate" UniqueName="HiddenStmtDate"
                                        DataFormatString="{0:MM-dd-yyyy}" Visible="false">
                                        <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="0px" HorizontalAlign="Center" VerticalAlign="top" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
