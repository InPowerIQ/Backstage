<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RefundReceipts.aspx.vb"
    Inherits="MailRoom_RefundReceipts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRefundRecip" runat="server">
        <telerik:RadScriptManager ID="rsmRefundRecp" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRefundRecep" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramRefundRecep" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRefundRecep">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRefundRecep" LoadingPanelID="ralpRefundRecep" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbrefundRecep" runat="server">
            <script type="text/javascript">

                var OpenAmt;
                var ApplyAmt;
                var AmtLesThenZero = "NO";
                var AmtGrtThan = "NO";
                var NumApp;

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

                function rgRefRecepFind_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = 150 + "px";
                    }
                }

                function rbFind_OnClientClicked(sender, args) {
                    var grid = $find("<%= rgRefRecepFind.ClientID  %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn")
                    txtfidssn.value = "";

                    var txtMemberID = $telerik.findElement(filterRow[0], "member_id")
                    txtMemberID.value = "";

                    var txtName = $telerik.findElement(filterRow[0], "name")
                    txtName.value = "";

                    var txtAmtDep = $telerik.findElement(filterRow[0], "amount_dep")
                    txtAmtDep.value = "";

                    var txtChkDate = $telerik.findElement(filterRow[0], "chk_date")
                    txtChkDate.value = "";

                    var txtChkRegType = $telerik.findElement(filterRow[0], "chk_reg_type")
                    txtChkRegType.value = "";

                    var txtMemo = $telerik.findElement(filterRow[0], "Memo")
                    txtMemo.value = "";

                    var txtChkNumber = $telerik.findElement(filterRow[0], "chk_number")
                    txtChkNumber.value = "";

                    EmptyGrid();
                    $find("<%= rwRefRecpFind.ClientID %>").show();
                    return false;
                }

                function EmptyGrid() {
                    var rgRefRecepFind = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView();
                    rgRefRecepFind.clearSelectedItems();
                    rgRefRecepFind.set_virtualItemCount(0);
                    rgRefRecepFind.set_dataSource(new Array());
                    rgRefRecepFind.dataBind();
                    $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    $find("<%= rgRefRecepFind.ClientID %>").get_element().style.height = "100" + "px";
                    $find("<%= rgRefRecepFind.ClientID %>").repaint();
                    $find("<%= rwRefRecpFind.ClientID %>").set_height(document.getElementById("<%= tblRefRecpFind.ClientID %>").clientHeight + 90 + "px");
                }

                function rgRefRecepFind_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn")
                    var txtMemberID = $telerik.findElement(filterRow[0], "member_id")
                    var txtName = $telerik.findElement(filterRow[0], "name")
                    var txtAmtDep = $telerik.findElement(filterRow[0], "amount_dep")
                    var txtChkDate = $telerik.findElement(filterRow[0], "chk_date")
                    var txtChkRegType = $telerik.findElement(filterRow[0], "chk_reg_type")
                    var txtMemo = $telerik.findElement(filterRow[0], "Memo")
                    var txtChkNumber = $telerik.findElement(filterRow[0], "chk_number")
                    if (txtfidssn.value == "" && txtMemberID.value =="" && txtName.value == "" && txtAmtDep.value == "" && txtChkDate.value == "" && txtChkRegType.value == "" && txtMemo.value == "" && txtChkNumber.value == "")
                        EmptyGrid();
                    else
                        BindGrpGrid();
                }

                function BindGrpGrid() {
                    var sortExpressions = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_filterExpressions();

                    var sortExpressionsAsSQL = sortExpressions.toString();
                    var filterExpressionsAsSQL = filterExpressions.toString();

                    for (var RecItem = 0; RecItem < $find("<%=rgRefRecepFind.ClientID%>").get_masterTableView().get_dataItems().length; RecItem++) {
                        $find("<%=rgRefRecepFind.ClientID%>").get_masterTableView().get_dataItems()[RecItem].set_selected(false);
                    }

                    $find("<%= ralpRefundRecep.ClientID %>").show("<%= rgRefRecepFind.ClientID %>");
                    wsMailRoom.GetRefundReceipts(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetRefundRecepListSuccess, GetRefundRecepListFailure);
                    return false;
                }

                function rgRefRecepFind_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfChkRegId.ClientID %>").value = args.getDataKeyValue("ChkRegId");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = args.getDataKeyValue("pty_id");
                    document.getElementById("<%= hfFidSsn.ClientID %>").value = args.getDataKeyValue("fid_ssn");
                    $find("<%= rwRefRecpFind.ClientID %>").close();
                    document.getElementById("<%= btnClick.ClientID %>").click();
                }

                function GetRefundRecepListSuccess(RefundRecepList) {
                    var rgRefRecepFind = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView();
                    if (RefundRecepList.length > 0) {
                        if (RefundRecepList[0].Description != "undefined") {
                            rgRefRecepFind.clearSelectedItems();
                            rgRefRecepFind.set_virtualItemCount(RefundRecepList[0].RowCount);
                            rgRefRecepFind.set_dataSource(RefundRecepList)
                            rgRefRecepFind.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgRefRecepFind.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");

                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_element().clientHeight + 90;
                                $find("<%= rgRefRecepFind.ClientID %>").get_element().style.height = Height + "px";
                                $find("<%= rgRefRecepFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgRefRecepFind.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgRefRecepFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgRefRecepFind.ClientID %>").get_element().style.height = $find("<%= rgRefRecepFind.ClientID %>").get_masterTableView().get_element().clientHeight + 90 + "px";
                                $find("<%= rgRefRecepFind.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(RefundRecepList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    $find("<%= rwRefRecpFind.ClientID %>").set_height(document.getElementById("<%= tblRefRecpFind.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= rgRefRecepFind.ClientID %>");
                }

                function GetRefundRecepListFailure(result) {
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= rgRefRecepFind.ClientID %>");
                    alert(result.get_message());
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

                function rcbBnkAcc_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgVwChkRegPym_OnRowSelected(sender, args) {
                    var pymid = args.getDataKeyValue("pym_id");
                    var lblOpenAmt = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("open_amount").innerText;
                    var rntbAmtDep = $telerik.findControl(document, "rntbAmtDep").get_value();
                    var rntApplyAmt = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntApplyAmt");
                    var AppAmt = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntApplyAmt").get_value();
                    var cbWriteOffChk = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findElement("cbWriteOffChk");
                    var appl = document.getElementById("<%=hfTotAppAmt.ClientID %>").value;
                    var chkregID = document.getElementById("<%=hfChkRegId.ClientID %>").value;
                    var rntbBalance = $telerik.findControl(document, "rntbBalance");
                    var BalanceAmt = $telerik.findControl(document, "rntbBalance").get_value();
                //var Balance = document.getElementById("<%=hfBalanceAmt.ClientID %>").value;

                    if (AppAmt == "") {
                        NumApp = 0;
                    }
                    else {
                        NumApp = AppAmt;
                    }

                    if (lblOpenAmt == "") {
                        OpenAmt = 0;
                    }
                    else {
                        OpenAmt = lblOpenAmt;
                    }

                    if ((NumApp == 0) && (OpenAmt != 0)) {
                        if (parseFloat(OpenAmt.replace(',', '')) <= parseFloat(BalanceAmt)) {
                            rntApplyAmt.set_value(OpenAmt);
                        }
                        else {
                            rntApplyAmt.set_value(BalanceAmt);
                        }
                    }
                    //                else {
                    //                    NumApp = "";
                    //                }



                    if (cbWriteOffChk.checked == true) {
                        NumApp = "";
                        rntApplyAmt.set_value(NumApp);
                    }
                }

                function rgVwChkRegPym_OnRowDeselected(sender, args) {
                    var chkregID = document.getElementById("<%=hfChkRegId.ClientID %>").value
                    var rntApplyAmt = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntApplyAmt");
                    var AppAmt = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].findControl("rntApplyAmt").get_value();

                    if (AppAmt != "") {
                        AppAmt = "";
                        rntApplyAmt.set_value(AppAmt);
                    }
                    else if (AppAmt == "0") {
                        AppAmt = "";
                        rntApplyAmt.set_value(AppAmt);
                    }
                }

                function rgVwChkRegPym_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = 300 + "px";
                    }
                }

                function rntApplyAmt_OnValueChanged(sender, args) {
                    var rntbAmtDep = $telerik.findControl(document, "rntbAmtDep").get_value()
                    var rntApplyAmt = sender.get_value();
                    var appl = document.getElementById("<%=hfTotAppAmt.ClientID %>").value
                    var chkregID = document.getElementById("<%=hfChkRegId.ClientID %>").value
                    var lblOpenAmt = document.getElementById(sender.get_id().replace("rntApplyAmt", "lblOpenAmt")).innerHTML;
                    var rntbBalance = $telerik.findControl(document, "rntbBalance");

                    if (parseFloat(rntApplyAmt) > parseFloat(lblOpenAmt.replace(',', ''))) {
                        alert("The amount to apply exceeds the open amount");
                        wsMailRoom.GetBalance(rntbAmtDep, appl, chkregID, rntApplyAmt, getsuccess, getfailure);

                        function getsuccess(result) {
                            rntbBalance.set_value(result);
                            sender.focus();
                        }

                        function getfailure(result) {
                            alert(result);
                        }

                        AmtGrtThan = "YES";
                        return false;
                    }
                    else if (parseFloat(rntApplyAmt) < 0) {
                        alert("The amount to apply cannot be less than 0");
                        wsMailRoom.GetBalance(rntbAmtDep, appl, chkregID, rntApplyAmt, getAppsuccess, getAppfailure);
                        AmtLesThenZero = "YES";
                        function getAppsuccess(result) {
                            rntbBalance.set_value(result);
                            sender.focus();
                        }

                        function getAppfailure(result) {
                            alert(result);
                        }
                    }
                    else {
                        AmtLesThenZero = "NO";
                        AmtGrtThan = "NO";
                        wsMailRoom.GetBalance(rntbAmtDep, appl, chkregID, rntApplyAmt, getAppsuccess, getAppfailure);
                        function getAppsuccess(result) {
                            rntbBalance.set_value(result);
                        }

                        function getAppfailure(result) {
                            alert(result);
                        }
                    }
                    if (rntApplyAmt == "") {
                        rntApplyAmt = 0;
                    }
                }

                function rntbChkNumber_OnValueChanged(sender, args) {
                    var deposit_ptyID = document.getElementById("<%= hfPtyID.ClientID %>").value;
                    var rcbBnkAcc = $telerik.findControl(document, "rcbBnkAcc").get_value();
                    var rntbChkNumber = $telerik.findControl(document, "rntbChkNumber").get_value();
                    var valChkNumber = document.getElementById("<%= hfChkNumber.ClientID %>").value;

                    if (valChkNumber == rntbChkNumber) {
                        PageMethods.validate_deposit(deposit_ptyID, rcbBnkAcc, rntbChkNumber, getValDepSuccess, getValDepFailure);
                    }
                }

                function getValDepSuccess(result) {
                    if (result != "") {
                        alert(result);
                        $telerik.findControl(document, "rntbChkNumber").focus();
                    }
                }

                function getValDepFailure(result) {
                    alert(result);
                }

                function rntbAmtDep_OnValueChanged(sender, args) {
                    var chkregID = document.getElementById("<%= hfChkRegId.ClientID %>").value
                    var rntbAmtDep = sender.get_value();
                    var applDep = document.getElementById("<%= hfTotAppAmt.ClientID %>").value
                    var rntbBalance = $telerik.findControl(document, "rntbBalance");
                    var BalanceAmt = $telerik.findControl(document, "rntbBalance").get_value();
                    var rntApplyAmt = 0;

                    wsMailRoom.GetBalance(rntbAmtDep, applDep, chkregID, rntApplyAmt, getDepositsuccess, getDepositfailure);

                    function getDepositsuccess(result) {
                        $telerik.findControl(document, "rntbBalance").set_value(result);
                    }

                    function getDepositfailure(result) {
                        rntbAmtDep.focus();
                        alert(result);
                    }
                }

                function rntbBalance_OnValueChanged(sender, args) {
                    var DepAmt, BalanceAmt;
                    var BalAmt = sender.get_value();
                    var amt_dep = $telerik.findControl(document, "rntbAmtDep").get_value();
                    if (amt_dep == "") {
                        DepAmt = 0;
                    }
                    if (BalAmt == "") {
                        BalanceAmt = 0;
                    }
                    if ((DepAmt != 0) && (BalanceAmt == 0)) {
                        //                    alert("Insufficient Balance.");
                        //                    sender.focus();
                    }
                }
                //                PageMethods.validate_balance(amt_dep, BalAmt, getValBalSuccess, getValBalFailure);

                //                function getValBalSuccess(result) {
                //                    if (result != "") {
                //                        alert(result);
                //                    }
                //                }

                //                function getValBalFailure(result) {
                //                    var rntbBalance = $telerik.findControl(document, "rntbBalance");
                //                    rntbBalance.focus();
                //                    alert(result);
                //                }


                function rwRefundDetails_OnClientShow(sender, args) {
                    rgClaimHdrs_OnGridCreated($find("<%= rgClaimHdrs.ClientID %>"), '')
                    rgClaimHdrs_OnGridCreated($find("<%= rgClaimDetails.ClientID %>"), '')
                }

                function rwRefRecpFind_OnClientShow(sender, args) {
                    rgRefRecepFind_OnGridCreated($find("<%= rgRefRecepFind.ClientID %>"), '')
                }

                function rgClaimHdrs_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var rwRefundDetails = $find("<%=rwRefundDetails.ClientID%>");

                    if (sender.get_id() == "rwRefundDetails_C_rgClaimHdrs") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = 130 + "px";
                        }
                    }

                    if (sender.get_id() == "rwRefundDetails_C_rgClaimDetails") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = 130 + "px";
                        }
                    }
                    if (rwRefundDetails != null) {
                        rwRefundDetails.set_height(document.getElementById("<%= tblRefundClaims.ClientID %>").clientHeight + 70 + "px");
                    }
                }

                function rbDetails_OnClientClicked(sender, args) {
                    if (AmtLesThenZero == "YES") {
                        alert("The amount to apply cannot be less than 0");
                        return false;
                    }
                    else if (AmtGrtThan == "YES") {
                        alert("The amount to apply exceeds the open amount");
                        return false;
                    }

                    var rgVwChkRegPym = $find("<%= rgVwChkRegPym.ClientID %>");
                    if (rgVwChkRegPym.get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpRefundRecep.ClientID %>").show("<%= tblRefundRecep.ClientID %>");
                        var pymid = rgVwChkRegPym.get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pym_id");
                        var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView();
                        wsMailRoom.GetClmHdrDetails(pymid, rgClaimHdrs.get_sortExpressions().toString(), GetClmHdrDetailsSuccess, GetClmHdrDetailsFailure)
                        function GetClmHdrDetailsSuccess(Result) {
                            if (Result.length > 0) {
                                if (Result[0].ErrMsg == "SUCCESS") {
                                    rgClaimHdrs.clearSelectedItems();
                                    rgClaimHdrs.set_virtualItemCount(Result[0].RowCount);
                                    rgClaimHdrs.set_dataSource(Result);
                                    rgClaimHdrs.dataBind();
                                    $find("<%= rtbClmHdrsTotal.ClientID %>").set_value(Result[0].Total);
                                }
                            }
                            else {
                                ClmHdrsEmptyGrid()
                            }
                        }
                        function GetClmHdrDetailsFailure(Result) {
                            $find("<%= ralpRefundRecep.ClientID %>").hide("<%= tblRefundRecep.ClientID %>");
                            alert(Result.get_message());
                        }
                    }
                    else {
                        alert("Please select a Receipt");
                    }
                }

                function ClmHdrsEmptyGrid() {
                    $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwRefundDetails.ClientID %>").set_height(document.getElementById("<%= tblRefundClaims.ClientID %>").clientHeight + 50);
                    $find("<%=rwRefundDetails.ClientID %>").show();
                }

                function rgClaimHdrs_OnDataBound(sender, args) {
                    var dataItems = $find("<%=rgClaimHdrs.ClientID%>").get_masterTableView().get_dataItems();
                    if (dataItems.length > 0) {
                        dataItems[0].set_selected(true);
                    }
                }

                function rgClaimDetails_OnDataBound(sender, args) {
                    var dataItems = $find("<%=rgClaimDetails.ClientID%>").get_masterTableView().get_dataItems();
                    if (dataItems.length > 0) {
                        dataItems[0].set_selected(true);
                    }
                }

                function rbRefundReceSave_OnClientClicking(sender, args) {

                    if (AmtLesThenZero == "YES") {
                        alert("The amount to apply cannot be less than 0");
                        args.set_cancel(true);
                    }

                    else if (AmtGrtThan == "YES") {
                        alert("The amount to apply exceeds the open amount");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgVwChkRegPym.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        if (document.getElementById("<%= hfPymID.ClientId %>").value == "") {
                            alert("Please select a Receipt");
                            args.set_cancel(true);
                        }
                    }
                    else if (document.getElementById("<%= hfChkRegId.ClientID %>").value == "") {
                        alert("Please select a Receipt");
                        args.set_cancel(true);
                    }
                }

                function rgClaimHdrs_OnRowSelected(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems(0).length != 0) {
                        document.getElementById("<%= hfClmHdrID.ClientID %>").value = args.getDataKeyValue("ClmHdrId");
                        var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>").get_masterTableView();
                        wsMailRoom.GetDetails(args.getDataKeyValue("ClmHdrId"), rgClaimDetails.get_sortExpressions().toString(), GetDetailsSuccess, GetDetailsFailure)
                    }
                }

                function GetDetailsSuccess(Result) {
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>").get_masterTableView();
                            rgClaimDetails.clearSelectedItems();
                            rgClaimDetails.set_virtualItemCount(Result[0].RowCount);
                            rgClaimDetails.set_dataSource(Result);
                            rgClaimDetails.dataBind();
                            $find("<%= ralpRefundRecep.ClientID %>").hide("<%= tblRefundRecep.ClientID %>");
                            $find("<%=rwRefundDetails.ClientID %>").show();
                        }
                    }
                    else {
                        ClmDetailsEmptyGrid()
                    }
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= tblRefundRecep.ClientID %>");
                }

                function ClmDetailsEmptyGrid() {
                    $find("<%= rgClaimDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgClaimDetails.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwRefundDetails.ClientID %>").set_height(document.getElementById("<%= tblRefundClaims.ClientID %>").clientHeight + 50);
                    $find("<%=rwRefundDetails.ClientID %>").show();
                }

                function GetDetailsFailure(Result) {
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= tblRefundRecep.ClientID %>");
                    alert(Result.get_message());
                }

                function cbWriteOffChk_onclick(sender) {
                    var cbWriteOffChk = document.getElementById(sender.id);
                    var rntbApplyAmt = $find(sender.id.replace("cbWriteOffChk", "rntApplyAmt"));
                    var rntApplyAmt = rntbApplyAmt.get_value();
                    var rntbBalance = $telerik.findControl(document, "rntbBalance");
                    var BalanceAmt = $telerik.findControl(document, "rntbBalance").get_value();
                    var lblOpenAmt = document.getElementById(sender.id.replace("cbWriteOffChk", "lblOpenAmt")).innerHTML;
                    var rgVwChkRegPym = $find("<%= rgVwChkRegPym.ClientID %>");
                    var ApplyAmt;

                    if (rntApplyAmt == "") {
                        ApplyAmt = 0;
                    }
                    else {
                        ApplyAmt = rntApplyAmt;
                    }

                    if (rntApplyAmt == "0") {
                        ApplyAmt = "";
                    }

                    if ((cbWriteOffChk.checked == true) && (ApplyAmt > 0)) {
                        cbWriteOffChk.checked = false;
                        alert("Cannot write off when apply amount exists");
                        rntbApplyAmt.set_value(ApplyAmt);
                        return false;
                    }

                    if (rgVwChkRegPym.get_masterTableView().get_selectedItems().length != 0) {
                        if (lblOpenAmt == "") {
                            OpenAmt = 0;
                        }
                        else {
                            OpenAmt = lblOpenAmt;
                        }

                        if ((ApplyAmt == 0) && (OpenAmt != 0)) {
                            if (parseFloat(OpenAmt.replace(',', '')) <= parseFloat(BalanceAmt)) {
                                rntbApplyAmt.set_value(OpenAmt);
                            }
                            else {
                                rntbApplyAmt.set_value(BalanceAmt);
                            }
                        }
                        //                    else {
                        //                        ApplyAmt = "";
                        //                        rntbApplyAmt.set_value(ApplyAmt);
                        //                    }
                    }

                    if (cbWriteOffChk.checked == true) {
                        rntbApplyAmt.set_value("");
                    }
                }

                function rwRefundDetails_OnClientClose(sender, eventArgs) {
                    var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView();
                    if (rgClaimHdrs != null) {
                        rgClaimHdrs.set_dataSource(new Array());
                        rgClaimHdrs.dataBind();
                        $find("<%=rwRefundDetails.ClientID%>").Close();
                    }
                }

                function rbRefReq_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= hfChkRegId.ClientID %>").value == "") {
                        alert("Please select a Receipt");
                    }
                }

                function rgSSN_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = 150 + "px";
                    }
                }

                function imgSearchRefund_OnClientClicked(sender, args) {
                    var grid = $find("<%= rgSSN.ClientID  %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    txtfidssn.value = "";

                    var txtmemberid = $telerik.findElement(filterRow[0], "member_id");
                    txtmemberid.value = "";

                    var txtProvider = $telerik.findElement(filterRow[0], "provider");
                    txtProvider.value = "";

                    var txtOrigClaimNum = $telerik.findElement(filterRow[0], "orig_claim_ref");
                    txtOrigClaimNum.value = "";

                    var txtReqAmt = $telerik.findElement(filterRow[0], "requested_amt");
                    txtReqAmt.value = "";

                    var txtOpenAmt = $telerik.findElement(filterRow[0], "open_amt");
                    txtOpenAmt.value = "";

                    var txtCreationDate = $telerik.findElement(filterRow[0], "creation_date");
                    txtCreationDate.value = "";

                    var txtBankName = $telerik.findElement(filterRow[0], "bnk_acc_name");
                    txtBankName.value = "";

                    var txtBankCode = $telerik.findElement(filterRow[0], "bnk_acc_code");
                    txtBankCode.value = "";

                    EmptyRefundGrid();
                    $find("<%= rwTINSSN.ClientID %>").show();
                    return false;
                }

                function EmptyRefundGrid() {
                    var rgSSN = $find("<%= rgSSN.ClientID %>").get_masterTableView();
                    rgSSN.clearSelectedItems();
                    rgSSN.set_virtualItemCount(0);
                    rgSSN.set_dataSource(new Array());
                    rgSSN.dataBind();
                    $find("<%= rgSSN.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    $find("<%= rgSSN.ClientID %>").get_element().style.height = "100" + "px";
                    $find("<%= rgSSN.ClientID %>").repaint();
                    $find("<%= rwTINSSN.ClientID %>").set_height(document.getElementById("<%= tblSSN.ClientID %>").clientHeight + 90 + "px");
                }

                function rgSSN_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtfidssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var txtmemberid = $telerik.findElement(filterRow[0], "member_id");
                    var txtProvider = $telerik.findElement(filterRow[0], "provider");
                    var txtOrigClaimNum = $telerik.findElement(filterRow[0], "orig_claim_ref");
                    var txtReqAmt = $telerik.findElement(filterRow[0], "requested_amt");
                    var txtOpenAmt = $telerik.findElement(filterRow[0], "open_amt");
                    var txtCreationDate = $telerik.findElement(filterRow[0], "creation_date");
                    var txtBankName = $telerik.findElement(filterRow[0], "bnk_acc_name");
                    var txtBankCode = $telerik.findElement(filterRow[0], "bnk_acc_code");
                    if (txtfidssn.value == "" && txtmemberid.value == "" && txtProvider.value == "" && txtOrigClaimNum.value == "" && txtReqAmt.value == "" && txtCreationDate.value == "" && txtOpenAmt.value == "" && txtBankName.value == "" && txtBankCode.value == "")
                        EmptyRefundGrid();
                    else
                        BindRefundGrid();
                }

                function BindRefundGrid() {
                    var sortExpressions = $find("<%= rgSSN.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgSSN.ClientID %>").get_masterTableView().get_filterExpressions();

                    var sortExpressionsAsSQL = sortExpressions.toString();
                    var filterExpressionsAsSQL = filterExpressions.toString();

                    for (var RecItem = 0; RecItem < $find("<%=rgSSN.ClientID%>").get_masterTableView().get_dataItems().length; RecItem++) {
                        $find("<%=rgSSN.ClientID%>").get_masterTableView().get_dataItems()[RecItem].set_selected(false);
                    }

                    $find("<%= ralpRefundRecep.ClientID %>").show("<%= rgSSN.ClientID %>");
                    wsMailRoom.GetRefundReceiptDropDown(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetRefundListSuccess, GetRefundListFailure);
                    return false;
                }

                function rgSSN_OnRowSelected(sender, args) {
                    $telerik.findControl(document, "rtbTINSSN").set_value(args.getDataKeyValue("fid_ssn"));
                    $telerik.findControl(document, "rtbMemberID").set_value(args.getDataKeyValue("member_id"));
                    $telerik.findControl(document, "rtbLstNme").set_value(args.getDataKeyValue("provider"));
                    if (args.getDataKeyValue("bnk_acc_code") != null) {
                        $telerik.findControl(document, "rcbBnkAcc").set_text(args.getDataKeyValue("bnk_acc_code"));
                    }
                    document.getElementById("<%= hfPtyID.ClientID %>").value = args.getDataKeyValue("pty_id");
                    $find("<%= rwTINSSN.ClientID %>").close();
                }

                function GetRefundListSuccess(RefundRecList) {
                    var rgSSN = $find("<%= rgSSN.ClientID %>").get_masterTableView();
                    if (RefundRecList.length > 0) {
                        if (RefundRecList[0].Description != "undefined") {
                            rgSSN.clearSelectedItems();
                            rgSSN.set_virtualItemCount(RefundRecList[0].RowCount);
                            rgSSN.set_dataSource(RefundRecList)
                            rgSSN.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgSSN.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");

                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgSSN.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgSSN.ClientID %>").get_masterTableView().get_element().clientHeight + 90;
                                $find("<%= rgSSN.ClientID %>").get_element().style.height = Height + "px";
                                $find("<%= rgSSN.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgSSN.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgSSN.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgSSN.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgSSN.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgSSN.ClientID %>").get_element().style.height = $find("<%= rgSSN.ClientID %>").get_masterTableView().get_element().clientHeight + 90 + "px";
                                $find("<%= rgSSN.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(RefundRecList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyRefundGrid();
                    }

                    $find("<%= rwTINSSN.ClientID %>").set_height(document.getElementById("<%= tblSSN.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= rgSSN.ClientID %>");
                }

                function GetRefundListFailure(result) {
                    $find("<%= ralpRefundRecep.ClientID %>").hide("<%= rgSSN.ClientID %>");
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblRefundRecep" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <asp:Button ID="btnClick" runat="server" Style="display: none;" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfChkRegId" runat="server" />
                        <asp:HiddenField ID="hfPtyID" runat="server" />
                        <asp:HiddenField ID="hfFidSsn" runat="server" />
                        <asp:HiddenField ID="hfTotAppAmt" runat="server" />
                        <asp:HiddenField ID="hfPymID" runat="server" />
                        <asp:HiddenField ID="hfClmHdrID" runat="server" />
                        <asp:HiddenField ID="hfChkNumber" runat="server" />
                        <asp:HiddenField ID="hfAmtDep" runat="server" />
                        <asp:HiddenField ID="hfBalanceAmt" runat="server" />
                        <asp:HiddenField ID="hfCheckRegNewID" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadDataForm ID="rdfChkReg" runat="server" RenderMode="Classic" DataSourceCount="0"
                            DataSourceID="sdsChkRegister" DataKeyNames="chk_reg_id,chk_number,amount_dep,fid_ssn,balance_amt">
                            <ValidationSettings ValidationGroup="vgChkRegister" CommandsToValidate="PerformInsert,Update" />
                            <ItemTemplate>
                            </ItemTemplate>
                            <EmptyDataTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                            <asp:ImageButton ID="imgInsSearchEmp" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipts" OnClientClick="return rbFind_OnClientClicked(this);"
                                                TabIndex="1" />
                                        </td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblTINSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                        </td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                        </td>
                                        <td style="width: 280px">
                                            <asp:Label ID="lblLstNme" runat="server" Text="Last Name"></asp:Label>
                                        </td>
                                        <td style="width: 190px">
                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account"></asp:Label>
                                        </td>
                                        <td style="width: 130px">
                                            <asp:Label ID="lblChkNum" runat="server" Text="Chk Num"></asp:Label>
                                        </td>                                        
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="imgAddRefund" runat="server" Height="18px" Width="18px" ToolTip="Add New Record"
                                                TabIndex="2" ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgAddRefund_OnClick" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTINSSN" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbMemberID" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" >
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbLstNme" runat="server" MaxLength="12" Width="270px" TabIndex="3"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbBnkAcc" runat="server" DataSourceID="sdsBnkAcc" DataTextField="bnk_acc_code"
                                                DataValueField="bnk_acc_id" EmptyMessage="Select" DropDownWidth="500px" Width="180px"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="4" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbBnkAcc_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblBnAcc" runat="server" Text="Bank Account"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItBnAcc" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItAccNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbChkNumber" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                MaxLength="20" TabIndex="5" Width="130px">
                                                <ClientEvents OnValueChanged="rntbChkNumber_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>

                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 30px"></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblProDate" runat="server" Text="Date"></asp:Label>
                                        </td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblDeposit" runat="server" Text="Deposit"></asp:Label>
                                        </td>
                                        <td style="width: 138px">
                                            <asp:Label ID="lblBalance" runat="server" Text="Balance"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpProDate" runat="server" Width="140px" AutoPostBack="false"
                                                MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                                                <DateInput ID="diInsDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="6">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbAmtDep" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="2" MaxLength="12"
                                                ReadOnly="true" TabIndex="7" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnValueChanged="rntbAmtDep_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBalance" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" TabIndex="8" Width="130px" EnabledStyle-HorizontalAlign="Right"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnValueChanged="rntbBalance_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Width="468px" TabIndex="9"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </EmptyDataTemplate>
                            <EditItemTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                            <asp:ImageButton ID="imgInsSearchEmp" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipts" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblTINSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                        </td>
                                        <td></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                        </td>
                                        <td style="width: 270px">
                                            <asp:Label ID="lblLstNme" runat="server" Text="Last Name"></asp:Label>
                                        </td>
                                        <td style="width: 185px">
                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account"></asp:Label>
                                        </td>
                                        <td style="width: 115px">
                                            <asp:Label ID="lblChkNum" runat="server" Text="Chk Num"></asp:Label>
                                        </td>

                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="imgAddRefund" runat="server" Height="18px" Width="18px" ToolTip="Add New Record"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgAddRefund_OnClick" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTINSSN" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Eval("fid_ssn") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblReqTIN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvTINSSN" runat="server" ControlToValidate="rtbTINSSN"
                                                ErrorMessage="<br/>Please select TIN/SSN" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 25px">
                                            <asp:ImageButton ID="imgSearchRefund" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search TIN/SSN" OnClientClick="return imgSearchRefund_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbMemberID" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Eval("member_id") %>'>
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbLstNme" runat="server" MaxLength="12" Width="260px" TabIndex="2"
                                                Text='<%#Eval("name")%>' ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbBnkAcc" runat="server" DataSourceID="sdsBnkAcc" DataTextField="bnk_acc_code"
                                                DataValueField="bnk_acc_id" SelectedValue='<%# Bind("bnk_acc_id") %>' EmptyMessage="Select"
                                                DropDownWidth="500px" Width="165px" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                TabIndex="3" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbBnkAcc_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblBnAcc" runat="server" Text="Bank Account"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItBnAcc" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItAccNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblReqBnk" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvBnkAcc" runat="server" ControlToValidate="rcbBnkAcc"
                                                ErrorMessage="<br/>Please select Bank Account" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbChkNumber" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                MaxLength="20" Text='<%#Eval("chk_number")%>' TabIndex="4" Width="115px">
                                                <ClientEvents OnValueChanged="rntbChkNumber_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 30px"></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblProDate" runat="server" Text="Date"></asp:Label>
                                        </td>
                                        <td></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblDeposit" runat="server" Text="Deposit"></asp:Label>
                                        </td>
                                        <td style="width: 138px">
                                            <asp:Label ID="lblBalance" runat="server" Text="Balance"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpProDate" runat="server" Width="140px" AutoPostBack="false"
                                                DbSelectedDate='<%# Bind("chk_date")%>' MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                MaxDate="01/01/3000">
                                                <DateInput ID="diInsDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="5">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqChkDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvChkDate" runat="server" ControlToValidate="rdpProDate"
                                                ErrorMessage="<br/>Please enter Date" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 25px">
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbAmtDep" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="2" MaxLength="12"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Text='<%#Eval("amount_dep")%>'
                                                TabIndex="6" Width="140px">
                                                <ClientEvents OnValueChanged="rntbAmtDep_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBalance" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Text='<%#Eval("balance_amt")%>' TabIndex="7" Width="130px" EnabledStyle-HorizontalAlign="Right"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnValueChanged="rntbBalance_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Width="435px" TabIndex="8"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%#Eval("memo")%>' Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="850px">
                                    <tr>
                                        <td align="center">
                                            <telerik:RadButton ID="rbInsSave" runat="server" Text="Update" AutoPostBack="true"
                                                CommandName="Update" ValidationGroup="vgChkRegister" TabIndex="9">
                                            </telerik:RadButton>
                                            <%--<telerik:RadButton ID="rbInsCancel" runat="server" Text="Cancel" AutoPostBack="true"
                                            CommandName="Cancel" TabIndex="10">
                                        </telerik:RadButton>--%>
                                            <telerik:RadButton ID="rbRefReq" runat="server" Text="Get Refund Requests" AutoPostBack="true"
                                                CommandName="Refund Requests" TabIndex="11" ValidationGroup="vgChkRegister">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 30px">
                                            <asp:ImageButton ID="imgInsSearchEmp" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Receipts" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblTINSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                        </td>
                                        <td></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                        </td>
                                        <td style="width: 270px">
                                            <asp:Label ID="lblLstNme" runat="server" Text="Last Name"></asp:Label>
                                        </td>
                                        <td style="width: 185px">
                                            <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Account"></asp:Label>
                                        </td>
                                        <td style="width: 115px">
                                            <asp:Label ID="lblChkNum" runat="server" Text="Chk Num"></asp:Label>
                                        </td>

                                    </tr>
                                    <tr>
                                        <td></td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTINSSN" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Eval("fid_ssn") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblReqTIN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvTINSSN" runat="server" ControlToValidate="rtbTINSSN"
                                                ErrorMessage="<br/>Please select TIN/SSN" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 25px">
                                            <asp:ImageButton ID="imgSearchRefund" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search TIN/SSN" OnClientClick="return imgSearchRefund_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbMemberID" runat="server" Width="140px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Eval("member_id") %>'>
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbLstNme" runat="server" MaxLength="12" Width="260px" TabIndex="2"
                                                Text='<%#Eval("name")%>' ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbBnkAcc" runat="server" DataSourceID="sdsBnkAcc" DataTextField="bnk_acc_code"
                                                DataValueField="bnk_acc_id" SelectedValue='<%# Bind("bnk_acc_id") %>' EmptyMessage="Select"
                                                DropDownWidth="500px" Width="165px" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                TabIndex="3" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbBnkAcc_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblBnAcc" runat="server" Text="Bank Account"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItBnAcc" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 150px;">
                                                                <asp:Label ID="lblItAccNum" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblReqBnk" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvBnkAcc" runat="server" ControlToValidate="rcbBnkAcc"
                                                ErrorMessage="<br/>Please select Bank Account" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbChkNumber" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                MaxLength="20" Text='<%#Eval("chk_number")%>' TabIndex="4" Width="115px">
                                                <ClientEvents OnValueChanged="rntbChkNumber_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>

                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 30px"></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblProDate" runat="server" Text="Date"></asp:Label>
                                        </td>
                                        <td></td>
                                        <td style="width: 150px">
                                            <asp:Label ID="lblDeposit" runat="server" Text="Deposit"></asp:Label>
                                        </td>
                                        <td style="width: 138px">
                                            <asp:Label ID="lblBalance" runat="server" Text="Balance"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpProDate" runat="server" Width="140px" AutoPostBack="false"
                                                DbSelectedDate='<%# Bind("chk_date")%>' MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                MaxDate="01/01/3000">
                                                <DateInput ID="diInsDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="5">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblReqChkDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvChkDate" runat="server" ControlToValidate="rdpProDate"
                                                ErrorMessage="<br/>Please enter Date" ForeColor="Red" ValidationGroup="vgChkRegister"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 25px">
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbAmtDep" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="2" MaxLength="12"
                                                TabIndex="6" Width="140px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnValueChanged="rntbAmtDep_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBalance" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" TabIndex="7" Width="130px" EnabledStyle-HorizontalAlign="Right"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnValueChanged="rntbBalance_OnValueChanged" />
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="80" Width="435px" TabIndex="8"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%#Eval("memo")%>' Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="850px">
                                    <tr>
                                        <td align="center">
                                            <%--<telerik:RadButton ID="rbInsSave" runat="server" Text="Save" AutoPostBack="true"
                                            CommandName="PerformInsert" ValidationGroup="vgChkRegister" TabIndex="9">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbInsCancel" runat="server" Text="Cancel" AutoPostBack="true"
                                            CommandName="Cancel" TabIndex="10">
                                        </telerik:RadButton>--%>
                                            <telerik:RadButton ID="rbRefReq" runat="server" Text="Get Refund Requests" AutoPostBack="true"
                                                CommandName="Refund Requests" TabIndex="11" ValidationGroup="vgChkRegister">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </InsertItemTemplate>
                        </telerik:RadDataForm>
                        <asp:SqlDataSource ID="sdsBnkAcc" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                              bnk_acc_id
                                            , bnk_acc_code
                                            , bnk_acc_num
                                            , description 
                                        FROM 
                                            bank_accounts 
                                        ORDER BY 
                                            bnk_acc_code"></asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsChkRegister" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                              cr.chk_reg_id
                                            , cr.pty_id                                             pty_id
                                            , cr.bnk_acc_id                                         bnk_acc_id
                                            , pts.fid_ssn                                           fid_ssn
                                            , pts.member_id                                         member_id 
                                            , pts.name                                              name
                                            , ba.bnk_acc_code                                       bnk_acc_code
                                            , TRIM(TO_CHAR(NVL(cr.amount_dep, 0), '9,999,999.99'))  amount_dep
                                            , TO_CHAR(cr.chk_date, 'MM-DD-RRRR')                    chk_date
                                            , cr.chk_reg_type                                       chk_reg_type
                                            , cr.memo                                               memo
                                            , cr.chk_number                                         chk_number
                                            , (SELECT NVL(cr.amount_dep, 0) - (NVL(pym_pkg.get_chk_reg_applied(cr.chk_reg_id), 0)) FROM check_register WHERE chk_reg_id = cr.chk_reg_id) balance_amt
                                       FROM
                                            check_register     cr
                                            LEFT JOIN parties       pts  ON  (pts.pty_id = cr.pty_id )
                                            LEFT JOIN bank_accounts ba   ON  (ba.bnk_acc_id = cr.bnk_acc_id)
                                       WHERE
                                            cr.chk_reg_id = :P_CHK_REG_ID
                                            AND cr.chk_reg_type = 'DEPOSIT' 
                                    ORDER BY
                                              pts.fid_ssn
                                            , pts.name">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfChkRegId" DbType="Int32" Name="P_CHK_REG_ID" PropertyName="Value"
                                    DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRefRecpFind" runat="server" Width="950px" AutoSize="true"
                            Behaviors="Close, Move" Modal="true" Title="Lists of Deposits" VisibleStatusbar="false"
                            KeepInScreenBounds="true" OnClientShow="rwRefRecpFind_OnClientShow">
                            <ContentTemplate>
                                <table id="tblRefRecpFind" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgRefRecepFind" runat="server" AllowFilteringByColumn="true"
                                                AllowSorting="false" AutoGenerateColumns="false" GridLines="None" Width="930px"
                                                AllowMultiRowSelection="false">
                                                <ClientSettings ClientEvents-OnCommand="rgRefRecepFind_OnCommand" ClientEvents-OnRowSelected="rgRefRecepFind_OnRowSelected"
                                                    ClientEvents-OnGridCreated="rgRefRecepFind_OnGridCreated">
                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                    ClientDataKeyNames="ChkRegId,pty_id,fid_ssn,chk_date">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No record to display.
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="Select">
                                                            <HeaderStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="ChkRegId" FilterControlAltText="Filter ChkRegId column"
                                                            SortExpression="ChkRegId" UniqueName="ChkRegId" Display="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="pty_id" FilterControlAltText="Filter pty_id column"
                                                            SortExpression="pty_id" UniqueName="pty_id" Display="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                            HeaderText="SSN" ReadOnly="True" SortExpression="fid_ssn" UniqueName="fid_ssn"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                                            HeaderText="Member ID" ReadOnly="True" SortExpression="member_id" UniqueName="member_id"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                            HeaderText="Name" ReadOnly="True" SortExpression="name" UniqueName="name" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" Wrap="false"
                                                                VerticalAlign="Top" />
                                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amount_dep" FilterControlAltText="Filter amount_dep column"
                                                            HeaderText="Deposit Amount" SortExpression="amount_dep" UniqueName="amount_dep"
                                                            CurrentFilterFunction="EqualTo" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="chk_date" FilterControlAltText="Filter chk_date column"
                                                            HeaderText="Check Date" SortExpression="chk_date" UniqueName="chk_date"
                                                            PickerType="None" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="78%">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="chk_reg_type" FilterControlAltText="Filter chk_reg_type column"
                                                            HeaderText="Register Type" SortExpression="chk_reg_type" UniqueName="chk_reg_type"
                                                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo column"
                                                            HeaderText="Memo" SortExpression="Memo" UniqueName="Memo" CurrentFilterFunction="StartsWith"
                                                            AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="chk_number" FilterControlAltText="Filter chk_number column"
                                                            HeaderText="Check Number" SortExpression="chk_number" UniqueName="chk_number"
                                                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                    <EditFormSettings>
                                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                                        </EditColumn>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblVwChkRegPym" runat="server">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgVwChkRegPym" runat="server" AutoGenerateColumns="false" Width="950px"
                                        AllowMultiRowSelection="false">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnRowSelected="rgVwChkRegPym_OnRowSelected" OnGridCreated="rgVwChkRegPym_OnGridCreated"
                                                OnRowDeselected="rgVwChkRegPym_OnRowDeselected" />
                                        </ClientSettings>
                                        <MasterTableView DataKeyNames="pym_id,total_applied_amount" ClientDataKeyNames="pym_id,total_applied_amount">
                                            <NoRecordsTemplate>
                                                No records to display.
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="ClientSelectColumn" HeaderText="App?">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="50px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn HeaderText="Orig Claim Num" DataField="orig_claim_ref" UniqueName="orig_claim_ref"
                                                    SortExpression="orig_claim_ref">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="pay_bat_id" FilterControlAltText="Filter column column"
                                                    HeaderText="Batch ID" UniqueName="pay_bat_id" SortExpression="pay_bat_id">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="refund_amt" FilterControlAltText="Filter column column"
                                                    HeaderText="Refund Amt" UniqueName="refund_amt" SortExpression="refund_amt" DataFormatString="{0:n2}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn UniqueName="open_amount" SortExpression="open_amount"
                                                    DataField="open_amount" AllowFiltering="false" DataType="System.Decimal" HeaderText="Open Amt">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblOpenAmt" runat="server" Text='<%# Eval("open_amount","{0:N2}") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="write_off_amt" FilterControlAltText="Filter column column"
                                                    HeaderText="Write-Off Amt" UniqueName="write_off_amt" SortExpression="write_off_amt"
                                                    DataFormatString="{0:n2}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn UniqueName="apply_amount" DataType="System.Decimal" HeaderText="Apply Amt">
                                                    <ItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntApplyAmt" runat="server" Type="Number" Width="100px"
                                                            AutoPostBack="false" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="2"
                                                            DataType="Decimal" EnabledStyle-HorizontalAlign="Right">
                                                            <ClientEvents OnValueChanged="rntApplyAmt_OnValueChanged" />
                                                        </telerik:RadNumericTextBox>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="Wo?" UniqueName="write_off_chk">
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbWriteOffChk" runat="server" onclick="return cbWriteOffChk_onclick(this)" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="50px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsVwChkRegPym" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="width: 950px" align="right">
                                    <telerik:RadButton ID="rbDetails" runat="server" Text="Details" AutoPostBack="false"
                                        OnClientClicked="rbDetails_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbRefundReceSave" runat="server" Text="Save" AutoPostBack="true"
                                        OnClientClicking="rbRefundReceSave_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadTextBox ID="rtbTotAppAmt" runat="server" Display="false">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tb1Details" runat="server" width="100%" height="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwRefundDetails" runat="server" Width="900px" Height="400px"
                                        Title="Claims" Modal="true" Behaviors="Close,Move" VisibleStatusbar="false" OnClientShow="rwRefundDetails_OnClientShow"
                                        OnClientClose="rwRefundDetails_OnClientClose">
                                        <ContentTemplate>
                                            <table id="tblRefundClaims" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgClaimHdrs" runat="server" Width="870px" AllowSorting="true">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnCommand="function(){}" OnGridCreated="rgClaimHdrs_OnGridCreated"
                                                                    OnRowSelected="rgClaimHdrs_OnRowSelected" OnDataBound="rgClaimHdrs_OnDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" DataKeyNames="ClmHdrId" ClientDataKeyNames="ClmHdrId">
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="ClmHdrId" DataType="System.Int32" FilterControlAltText="Filter ClmHdrId column"
                                                                        HeaderText="ClmHdrId" ReadOnly="True" SortExpression="ClmHdrId" UniqueName="ClmHdrId"
                                                                        Visible="false" AllowSorting="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ClmRefNum" DataType="System.String" FilterControlAltText="Filter ClmRefNum column"
                                                                        HeaderText="Claim Ref" SortExpression="ClmRefNum" UniqueName="ClmRefNum" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ClaimDate" FilterControlAltText="Filter ClaimDate column"
                                                                        HeaderText="Claim Date" SortExpression="ClaimDate" UniqueName="ClaimDate" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ClaimPaid" DataType="System.Int32" FilterControlAltText="Filter ClaimPaid column"
                                                                        HeaderText="Amount" SortExpression="ClaimPaid" UniqueName="ClaimPaid" DataFormatString="{0:n2}"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="FormTypCode" DataType="System.String" FilterControlAltText="Filter FormTypCode column"
                                                                        HeaderText="Form Type" SortExpression="FormTypCode" UniqueName="FormTypCode"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ClmStaCode" DataType="System.String" FilterControlAltText="Filter ClmStaCode column"
                                                                        HeaderText="Code" SortExpression="ClmStaCode" UniqueName="ClmStaCode" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ProviderSSN" DataType="System.String" FilterControlAltText="Filter ProviderSSN column"
                                                                        HeaderText="Provider TIN/SSN" SortExpression="ProviderSSN" UniqueName="ProviderSSN"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ProviderName" DataType="System.String" FilterControlAltText="Filter ProviderName column"
                                                                        HeaderText="Provider Name" SortExpression="ProviderName" UniqueName="ProviderName"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ProvFirstName" DataType="System.String" FilterControlAltText="Filter ProvFirstName column"
                                                                        HeaderText="Provider First Name" SortExpression="ProvFirstName" UniqueName="ProvFirstName"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PatientSSN" DataType="System.String" FilterControlAltText="Filter PatientSSN column"
                                                                        HeaderText="SSN" SortExpression="PatientSSN" UniqueName="PatientSSN" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PatientMemberID" DataType="System.String" FilterControlAltText="Filter PatientMemberID column"
                                                                        HeaderText="Member ID" SortExpression="PatientMemberID" UniqueName="PatientMemberID" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PatientName" DataType="System.String" FilterControlAltText="Filter PatientName column"
                                                                        HeaderText="Name" SortExpression="PatientName" UniqueName="PatientName" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PatientFirstName" DataType="System.String" FilterControlAltText="Filter PatientFirstName column"
                                                                        HeaderText="First Name" SortExpression="PatientFirstName" UniqueName="PatientFirstName"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="right" style="width: 28%">
                                                                    <asp:Label ID="lblRefundTotal" runat="server" Text="Total" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 72%">
                                                                    <telerik:RadNumericTextBox ID="rtbClmHdrsTotal" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                        NumberFormat-DecimalDigits="2" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgClaimDetails" runat="server" Width="870px" AllowSorting="true">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnCommand="function(){}" OnGridCreated="rgClaimHdrs_OnGridCreated"
                                                                    OnDataBound="rgClaimDetails_OnDataBound" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" DataKeyNames="ClmDetId" ClientDataKeyNames="ClmDetId">
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="ClmDetId" DataType="System.Int32" FilterControlAltText="Filter ClmDetId column"
                                                                        HeaderText="ClmDetId" ReadOnly="True" SortExpression="ClmDetId" UniqueName="ClmDetId"
                                                                        Visible="false" AllowSorting="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="DOSFrom" DataType="System.String" FilterControlAltText="Filter DOSFrom column"
                                                                        HeaderText="DOS From" SortExpression="DOSFrom" UniqueName="DOSFrom" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="DOSTo" FilterControlAltText="Filter DOSTo column"
                                                                        HeaderText="DOS To" SortExpression="DOSTo" UniqueName="DOSTo" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="EntertedPrcCode" DataType="System.Int32" FilterControlAltText="Filter EntertedPrcCode column"
                                                                        HeaderText="Proc Code" SortExpression="EntertedPrcCode" UniqueName="EntertedPrcCode"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="AmountPaid" DataType="System.String" FilterControlAltText="Filter AmountPaid column"
                                                                        HeaderText="Paid Amt" SortExpression="AmountPaid" UniqueName="AmountPaid" DataFormatString="{0:n2}"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="AmountCharged" DataType="System.String" FilterControlAltText="Filter AmountCharged column"
                                                                        HeaderText="Charge Amt" SortExpression="AmountCharged" UniqueName="AmountCharged"
                                                                        DataFormatString="{0:n2}" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="RepricedAmount" DataType="System.String" FilterControlAltText="Filter RepricedAmount column"
                                                                        HeaderText="Repriced Amt" SortExpression="RepricedAmount" UniqueName="RepricedAmount"
                                                                        DataFormatString="{0:n2}" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ContarctAmount" DataType="System.String" FilterControlAltText="Filter ContarctAmount column"
                                                                        HeaderText="Contract Disc" SortExpression="ContarctAmount" UniqueName="ContarctAmount"
                                                                        AllowSorting="false" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="IneligibleAmount" DataType="System.String" FilterControlAltText="Filter IneligibleAmount column"
                                                                        HeaderText="Inel Amt" SortExpression="IneligibleAmount" UniqueName="IneligibleAmount"
                                                                        DataFormatString="{0:n2}" AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="DeductableAmount" DataType="System.String" FilterControlAltText="Filter DeductableAmount column"
                                                                        HeaderText="Ded Amt" SortExpression="DeductableAmount" UniqueName="DeductableAmount"
                                                                        AllowSorting="false" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="CoPayAmount" DataType="System.String" FilterControlAltText="Filter CoPayAmount column"
                                                                        HeaderText="Copay Amt" SortExpression="CoPayAmount" UniqueName="CoPayAmount"
                                                                        AllowSorting="false" DataFormatString="{0:n2}">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridNumericColumn DataField="CoinsuranceAmount" UniqueName="CoinsuranceAmount"
                                                                        DataFormatString="{0:n2}" DataType="System.Decimal" HeaderText="Co-Ins Amount"
                                                                        AllowSorting="false">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridNumericColumn>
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
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwTINSSN" runat="server" Width="980px" AutoSize="true" Behaviors="Close, Move"
                            Modal="true" Title="Lists of Refunds" VisibleStatusbar="false" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblSSN" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSSN" runat="server" AllowFilteringByColumn="true" AllowSorting="false"
                                                AutoGenerateColumns="false" GridLines="None" Width="940px" AllowMultiRowSelection="false">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgSSN_OnGridCreated" OnCommand="rgSSN_OnCommand" OnRowSelected="rgSSN_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                    ClientDataKeyNames="pty_id,fid_ssn,provider,bnk_acc_code,member_id">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No record to display.
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="Select">
                                                            <HeaderStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="pty_id" FilterControlAltText="Filter pty_id column"
                                                            SortExpression="pty_id" UniqueName="pty_id" Display="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                            HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                         <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                                            HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="provider" FilterControlAltText="Filter provider column"
                                                            HeaderText="Provider" SortExpression="provider" UniqueName="provider" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                                Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Orig Claim Num" DataField="orig_claim_ref" FilterControlAltText="Filter orig_claim_ref column"
                                                            SortExpression="orig_claim_ref" UniqueName="orig_claim_ref" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="65%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="requested_amt" FilterControlAltText="Filter requested_amt column"
                                                            HeaderText="Requested Amount" SortExpression="requested_amt" UniqueName="requested_amt"
                                                            CurrentFilterFunction="EqualTo" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="open_amt" FilterControlAltText="Filter open_amt column"
                                                            HeaderText="Open Amount" SortExpression="open_amt" UniqueName="open_amt" CurrentFilterFunction="EqualTo"
                                                            AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                                            HeaderText="Creation Date" SortExpression="creation_date" UniqueName="creation_date"
                                                            PickerType="None" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="bnk_acc_name" FilterControlAltText="Filter bnk_acc_name column"
                                                            HeaderText="Bank Name" SortExpression="bnk_acc_name" UniqueName="bnk_acc_name"
                                                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="65%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bnk_acc_code" FilterControlAltText="Filter bnk_acc_code column"
                                                            HeaderText="Bank Code" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code"
                                                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" VerticalAlign="Top" />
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
