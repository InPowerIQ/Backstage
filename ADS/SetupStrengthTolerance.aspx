<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupStrengthTolerance.aspx.vb" Inherits="SetupStrengthTolerances" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="frmStrTolerances" runat="server">
        <telerik:RadScriptManager ID="rsmStrTolerances" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpStrTolerances" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbStrTolerances" runat="server">
            <script type="text/javascript" language="javascript">

                var StrTolType;
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rgStrTolerances.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgStrTolerances.ClientID %>").get_element(), "lnkStrTolClearFilter").style.display = "none";
                    $find("<%= rgTolCodes.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgTolCodes.ClientID %>").get_element(), "lnkTolCodesClearFilter").style.display = "none";
                    BindTolerances();
                }

                function rgStrTolerances_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID%>");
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


                    if ($telerik.findElement(rgStrTolerances.get_element(), "lnkStrTolShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.30;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.22;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = rgStrTolerances.GridDataDiv;
                    var dataHeight = rgStrTolerances.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                            rgStrTolerances.GridHeaderDiv.style.marginRight = "0px";
                            rgStrTolerances.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            rgStrTolerances.GridHeaderDiv.style.marginRight = "17px";
                            rgStrTolerances.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindTolerances() {
                    $find("<%= ralpStrTolerances.ClientID  %>").show("<%= tblStrTolerances.ClientID %>");
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID %>").get_masterTableView();
                    PageMethods.GetTolerances(rgStrTolerances.get_sortExpressions().toString(), rgStrTolerances.get_filterExpressions().toList(), GetTolerancesSuccess, GetTolerancesFailure);
                    return false;
                }

                function imgStrTolAddNewRecordButton_OnClientClick(sender, args) {
                    StrTolType = "INSERT";
                    document.getElementById("<%= hfStrTolLevId.ClientID %>").value = "";
                    $find("<%= rwStrTolerances.ClientID %>").set_title("Add Tolerance Level");
                    $find("<%= rwStrTolerances.ClientID %>").show();
                    var rtbToleranceLevels = $find("<%= rtbToleranceLevels.ClientID %>");
                    rtbToleranceLevels._textBoxElement.readOnly = false;
                    rtbToleranceLevels.set_enabled = false;
                    rtbToleranceLevels.focus();
                    document.getElementById("<%= cbDisplay.ClientID %>").checked = false;
                    return false;
                }

                function GetTolerancesSuccess(result) {
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgStrTolerances.set_virtualItemCount(result[0].RowCount);
                            rgStrTolerances.set_dataSource(result);
                            rgStrTolerances.clearSelectedItems();
                            rgStrTolerances.dataBind();
                            rgStrTolerances_OnGridCreated($find("<%= rgStrTolerances.ClientID %>"), '');
                            if (rgStrTolerances.get_selectedItems().length == 0)
                                rgStrTolerances.selectItem(rgStrTolerances.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyTolerances();
                        $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblStrTolerances.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblStrTolerances.ClientID %>");
                }

                function GetTolerancesFailure(result) {
                    $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblStrTolerances.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyTolerances() {
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID %>").get_masterTableView();
                    rgStrTolerances.clearSelectedItems();
                    rgStrTolerances.set_virtualItemCount(0);
                    rgStrTolerances.set_dataSource(new Array());
                    rgStrTolerances.dataBind();
                    rgStrTolerances_OnGridCreated($find("<%= rgStrTolerances.ClientID%>"), '');
                }

                function rgStrTolerances_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        $find("<%= rgStrTolerances.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindTolerances();
                    }

                    if (args.get_commandName() == "Edit") {
                        StrTolType = "UPDATE";
                        var rtbToleranceLevels = $find("<%= rtbToleranceLevels.ClientID %>");
                        var cbDisplay = document.getElementById("<%= cbDisplay.ClientID %>");
                        document.getElementById("<%= hfStrTolLevId.ClientID %>").value = $find("<%= rgStrTolerances.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["str_tol_lev_id"];
                        rtbToleranceLevels.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tolerance_level"));
                        rtbToleranceLevels._textBoxElement.readOnly = true;
                        rtbToleranceLevels.set_enabled = true;
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_flag") == "Y")
                            cbDisplay.checked = true
                        else
                            cbDisplay.checked = false;
                        $find("<%= rwStrTolerances.ClientID %>").set_title("Edit Tolerance level");
                        $find("<%= rwStrTolerances.ClientID %>").show();
                        rtbToleranceLevels.focus();
                    }
                }

                function rgStrTolerances_OnRowDataBound(sender, args) {
                    var cbDisplay = args.get_item().findElement("cbDisplay");
                    if (args.get_item().get_dataItem().display_flag == "Y")
                        cbDisplay.checked = true;
                    else
                        cbDisplay.checked = false;
                    if (document.getElementById("<%= hfStrTolLevId.ClientID %>").value == args.get_item().get_dataItem().str_tol_lev_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rwStrTolerances_OnClientClose(sender, args) {
                    StrTolType = "";
                    $find("<%= rtbToleranceLevels.ClientID %>").set_value("");
                    document.getElementById("<%= cbDisplay.ClientID %>").checked = false;
                }

                function rbStrTolerancesSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgTolLevels")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpStrTolerances.ClientID %>").show("<%= tblStrToleranceLevels.ClientID %>");
                        var cbDisplay = "N";
                        if (document.getElementById("<%= cbDisplay.ClientID %>").checked == true)
                            cbDisplay = "Y";
                        PageMethods.StrTolerancesSave(StrTolType, $find("<%= rtbToleranceLevels.ClientID %>").get_value(), cbDisplay, document.getElementById("<%= hfStrTolLevId.ClientID %>").value, StrTolerancesSaveSuccess, StrTolerancesSaveFailure);
                    }
                }

                function StrTolerancesSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwStrTolerances.ClientID %>").close();
                        document.getElementById("<%= hfStrTolLevId.ClientID %>").value = result.split("|")[1];
                        BindTolerances();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpStrTolerances.ClientID %>").hide("<%= tblStrToleranceLevels.ClientID %>");
                }

                function StrTolerancesSaveFailure(result) {
                    $find("<%= ralpStrTolerances.ClientID %>").hide("<%= tblStrToleranceLevels.ClientID %>");
                    alert(result.split("|")[1]);
                }

                function rbStrTolerancesCancel_OnClientClicked(sender, args) {
                    $find("<%= rwStrTolerances.ClientID %>").close();
                }

                function rgTolCodes_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID%>");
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


                    if ($telerik.findElement(rgTolCodes.get_element(), "lnkTolCodesShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.70;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = rgTolCodes.GridDataDiv;
                    var dataHeight = rgTolCodes.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            rgTolCodes.GridHeaderDiv.style.marginRight = "0px";
                            rgTolCodes.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            rgTolCodes.GridHeaderDiv.style.marginRight = "17px";
                            rgTolCodes.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgTolCodes_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfTolCodeId.ClientID %>").value == args.get_item().get_dataItem().str_tol_cod_id)
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                }

                function rgTolCodes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        $find("<%= rgTolCodes.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindTolCodes();
                    }
                    if (args.get_commandName() == "Edit") {
                        StrTolType = "UPDATE";
                        var rtbToleranceCodes = $find("<%= rtbToleranceCodes.ClientID %>");
                        document.getElementById("<%= hfTolCodeId.ClientID %>").value = $find("<%= rgTolCodes.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["str_tol_cod_id"];
                        rtbToleranceCodes.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("code"));
                        rtbToleranceCodes._textBoxElement.readOnly = false;
                        rtbToleranceCodes.set_enabled = false;
                        $find("<%= rwTolCodes.ClientID %>").set_title("Edit Tolerance Code");
                        $find("<%= rwTolCodes.ClientID %>").show();
                        rtbToleranceCodes.focus();
                    }
                    if (args.get_commandName() == "Delete") {
                        StrTolType = "DELETE";
                        if (confirm("Are you sure you want to delete the Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("code") + "?")) {
                            PageMethods.TolCodesSave(StrTolType, "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("str_tol_cod_id"), TolCodesSaveSuccess, TolCodesSaveFailure);
                        }
                    }
                }

                function rbTolCodesSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgTolCodes")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpStrTolerances.ClientID %>").show("<%= tblTolCodes.ClientID %>");
                        PageMethods.TolCodesSave(StrTolType, $find("<%= rtbToleranceCodes.ClientID %>").get_value(), document.getElementById("<%= hfTolCodeId.ClientID %>").value, TolCodesSaveSuccess, TolCodesSaveFailure);
                    }
                }

                function TolCodesSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwTolCodes.ClientID %>").close();
                        document.getElementById("<%= hfTolCodeId.ClientID %>").value = result.split("|")[1];
                        BindTolCodes();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpStrTolerances.ClientID %>").hide("<%= tblTolCodes.ClientID %>");
                }

                function TolCodesSaveFailure(result) {
                    $find("<%= ralpStrTolerances.ClientID %>").hide("<%= tblTolCodes.ClientID %>");
                    alert(result.split("|")[1]);
                }

                function rwTolCodes_OnClientClose(sender, args) {
                    StrTolType = "";
                    $find("<%= rtbToleranceCodes.ClientID %>").set_value("");
                }

                function rbTolCodesCancel_OnClientClicked(sender, args) {
                    $find("<%= rwTolCodes.ClientID %>").close();
                }

                function lnkStrTolShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgStrTolerances.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgStrTolerances.ClientID%>").get_element(), "lnkStrTolClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgStrTolerances.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgStrTolerances.ClientID%>").get_element(), "lnkStrTolClearFilter").style.display = "none";
                        ClearTolerances();
                    }
                    return false;
                }

                function ClearTolerances() {
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID%>");
                    var filterRow = $telerik.$(rgStrTolerances.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "tolerance_level").value = "";
                    var rcbDisplayFlag = $telerik.findControl(filterRow[0], "rcbDisplayFlag");
                    if (rcbDisplayFlag.get_value() != "All") {
                        rcbDisplayFlag.findItemByText("All").select();
                    }
                    rgStrTolerances.get_masterTableView().get_filterExpressions().clear();
                    BindTolerances();
                }

                function imgStrTolRefersh_OnClientClick(sender, agrs) {
                    BindTolerances();
                    return false;
                }

                function lnkStrTolClearFilter_OnClientClick(sender, args) {
                    ClearTolerances();
                    return false;
                }

                function BindTolCodes() {
                    $find("<%= ralpStrTolerances.ClientID  %>").show("<%= tblTolCodes.ClientID %>");
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID %>").get_masterTableView();
                    PageMethods.GetTolCodes(rgTolCodes.get_currentPageIndex().toString(), rgTolCodes.get_pageSize().toString(),
                        rgTolCodes.get_sortExpressions().toString(), rgTolCodes.get_filterExpressions().toList(), GetTolCodesSuccess, GetTolCodesFailure);
                    return false;
                }

                function GetTolCodesSuccess(result) {
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgTolCodes.set_virtualItemCount(result[0].RowCount);
                            rgTolCodes.set_dataSource(result);
                            rgTolCodes.clearSelectedItems();
                            rgTolCodes.dataBind();
                            rgTolCodes_OnGridCreated($find("<%= rgTolCodes.ClientID %>"), '');
                            if (rgTolCodes.get_selectedItems().length == 0)
                                rgTolCodes.selectItem(rgTolCodes.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyTolCodes();
                        $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblTolCodes.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblTolCodes.ClientID %>");
                }

                function GetTolCodesFailure(result) {
                    $find("<%= ralpStrTolerances.ClientID  %>").hide("<%= tblTolCodes.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyTolCodes() {
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID %>").get_masterTableView();
                    rgTolCodes.clearSelectedItems();
                    rgTolCodes.set_virtualItemCount(0);
                    rgTolCodes.set_dataSource(new Array());
                    rgTolCodes.dataBind();
                    rgTolCodes_OnGridCreated($find("<%= rgTolCodes.ClientID%>"), '');
                }

                function lnkTolCodesShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgTolCodes.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgTolCodes.ClientID%>").get_element(), "lnkTolCodesClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgTolCodes.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTolCodes.ClientID%>").get_element(), "lnkTolCodesClearFilter").style.display = "none";
                        ClearTolCodes();
                    }
                    return false;
                }

                function ClearTolCodes() {
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID%>");
                    var filterRow = $telerik.$(rgTolCodes.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "code").value = "";
                    rgTolCodes.get_masterTableView().get_filterExpressions().clear();
                    BindTolCodes();
                }

                function imgTolCodesRefresh_OnClientClick(sender, agrs) {
                    BindTolCodes();
                    return false;
                }

                function lnkTolCodesClearFilter_OnClientClick(sender, args) {
                    ClearTolCodes();
                    return false;
                }

                function rtsStrengthTolerance_OnClientTabSelected(sender, args) {
                    var rtsStrengthTolerance = $find("<%=rtsStrengthTolerance.ClientID%>");
                    var rgStrTolerances = $find("<%= rgStrTolerances.ClientID%>");
                    var rgTolCodes = $find("<%= rgTolCodes.ClientID%>");
                    if (rtsStrengthTolerance.get_selectedTab().get_text() == "Tolerance Level") {
                        ClearTolerances();
                        rgStrTolerances.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgStrTolerances.get_element(), "lnkStrTolClearFilter").style.display = "none";
                        $telerik.findElement(rgStrTolerances.get_element(), "lnkStrTolShowFilter").innerHTML = "Show Filter";
                        BindTolerances();
                    }
                    else {
                        ClearTolCodes();
                        rgTolCodes.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgTolCodes.get_element(), "lnkTolCodesClearFilter").style.display = "none";
                        $telerik.findElement(rgTolCodes.get_element(), "lnkTolCodesShowFilter").innerHTML = "Show Filter";
                        BindTolCodes();
                    }
                }

                function imgTolCodesAddNewRecordButton_OnClientClick(sender, args) {
                    StrTolType = "INSERT";
                    var rtbToleranceCodes = $find("<%= rtbToleranceCodes.ClientID %>");
                    document.getElementById("<%= hfTolCodeId.ClientID %>").value = "";
                    $find("<%= rwTolCodes.ClientID %>").set_title("Add Tolerance Code");
                    $find("<%= rwTolCodes.ClientID %>").show();
                    rtbToleranceCodes._textBoxElement.readOnly = false;
                    rtbToleranceCodes.set_enabled = false;
                    rtbToleranceCodes.focus();
                    return false;
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <telerik:RadTabStrip ID="rtsStrengthTolerance" runat="server" MultiPageID="rmpStrengthTolerance" OnClientTabSelected="rtsStrengthTolerance_OnClientTabSelected">
                <Tabs>
                    <telerik:RadTab Text="Tolerance Level" Selected="true" PageViewID="rpvTolLevel"></telerik:RadTab>
                    <telerik:RadTab Text="Tolerance Code" PageViewID="rpvTolCodes"></telerik:RadTab>
                </Tabs>
            </telerik:RadTabStrip>
            <telerik:RadMultiPage ID="rmpStrengthTolerance" runat="server">
                <telerik:RadPageView ID="rpvTolLevel" runat="server" Selected="true">
                    <table id="tblStrTolerances" runat="server" style="table-layout: fixed">
                        <tr>
                            <td style="vertical-align: top">
                                <telerik:RadGrid ID="rgStrTolerances" runat="server" GridLines="None" Width="700px" AllowFilteringByColumn="true" AllowSorting="true"
                                    AutoGenerateColumns="false">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgStrTolerances_OnGridCreated" OnCommand="rgStrTolerances_OnCommand" OnRowDataBound="rgStrTolerances_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" AutoGenerateColumns="false" AllowSorting="true"
                                        ClientDataKeyNames="str_tol_lev_id,tolerance_level,display_flag">
                                        <NoRecordsTemplate>
                                            No Records to Display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblStrTolerances" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px; vertical-align: top">
                                                        <asp:ImageButton ID="imgStrTolAddNewRecordButton" runat="server" ToolTip="Add Tolerance Level"
                                                            CommandName="AddRecord" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgStrTolAddNewRecordButton_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; vertical-align: top">
                                                        <asp:LinkButton ID="lnkStrTolAddNewRecordButton" runat="server" Text="Add Tolerance Level"
                                                            CommandName="AddRecord" ToolTip="Add Tolerance Level" OnClientClick="return imgStrTolAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 70px; vertical-align: top">
                                                        <asp:LinkButton ID="lnkStrTolClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkStrTolClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 63px; vertical-align: top">
                                                        <asp:LinkButton ID="lnkStrTolShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkStrTolShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 20px; vertical-align: top">
                                                        <asp:ImageButton ID="imgStrTolRefersh" runat="server" ToolTip="Refersh" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgStrTolRefersh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn" InsertText="Save" UpdateText="Update"
                                                CancelText="Cancel">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="tolerance_level" FilterControlAltText="Filter tolerance_level column" AllowSorting="true"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Tolerance Level" AutoPostBackOnFilter="true"
                                                SortExpression="tolerance_level" UniqueName="tolerance_level">
                                                <HeaderStyle Width="260px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                <ItemStyle Width="260px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="display_flag" AllowSorting="true"
                                                HeaderText="Display?" SortExpression="display_flag" UniqueName="display_flag" FilterControlAltText="Filter display_flag column"
                                                AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDisplay" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDisplayFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDisplayflag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                <ItemStyle Width="50px" HorizontalAlign="center" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <telerik:RadWindow ID="rwStrTolerances" runat="server" Modal="true" VisibleStatusbar="false" CenterIfModal="true" Behaviors="Move,Close"
                        Width="480px" Height="120px" KeepInScreenBounds="true" OnClientClose="rwStrTolerances_OnClientClose">
                        <ContentTemplate>
                            <table id="tblStrToleranceLevels" runat="server" style="table-layout: fixed">
                                <tr>
                                    <td style="width: 130px; vertical-align: top">
                                        <asp:Label ID="lblToleranceLevels" runat="server" Text="Tolerance Level: "></asp:Label>
                                    </td>
                                    <td style="width: 190px; vertical-align: top">
                                        <telerik:RadTextBox ID="rtbToleranceLevels" runat="server" Width="150px" Style="text-transform: uppercase"
                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" 
                                            MaxLength="20">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvToleranceLevels" runat="server" Display="Dynamic" ControlToValidate="rtbToleranceLevels"
                                            ErrorMessage="Please enter Tolerance Level" ForeColor="Red" ValidationGroup="vgTolLevels"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 50px; vertical-align: top">
                                        <asp:Label ID="lblDisplay" runat="server" Text="Display? " Width="50px">
                                        </asp:Label>
                                    </td>
                                    <td style="width: 40px; vertical-align: top">
                                        <asp:CheckBox ID="cbDisplay" runat="server" TabIndex="2" />
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <tr>
                                    </tr>
                                    <td style="width: 150px"></td>
                                    <td style="vertical-align: top">
                                        <telerik:RadButton ID="rbStrTolerancesSave" runat="server" Text="Save" ValidationGroup="vgTolLevels"
                                            text-align="center" AutoPostBack="false" TabIndex="3" ToolTip="Save" OnClientClicked="rbStrTolerancesSave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbStrTolerancesCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            text-align="center" ToolTip="Cancel" TabIndex="4" OnClientClicked="rbStrTolerancesCancel_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </telerik:RadPageView>
                <telerik:RadPageView ID="rpvTolCodes" runat="server" Height="100%">
                    <table id="tblTolCodes" runat="server">
                        <tr>
                            <td style="vertical-align: top">
                                <telerik:RadGrid ID="rgTolCodes" runat="server" GridLines="None" Width="700px" AllowFilteringByColumn="true" AllowSorting="true"
                                    AutoGenerateColumns="false" AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgTolCodes_OnGridCreated" OnCommand="rgTolCodes_OnCommand" OnRowDataBound="rgTolCodes_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" AutoGenerateColumns="false" AllowSorting="true"
                                        ClientDataKeyNames="str_tol_cod_id,code">
                                        <NoRecordsTemplate>
                                            No Records to Display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblTolCodes" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px; vertical-align: top">
                                                        <asp:ImageButton ID="imgTolCodesAddNewRecordButton" runat="server" ToolTip="Add Tolerance Code"
                                                            CommandName="AddRecord" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgTolCodesAddNewRecordButton_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; vertical-align: top">
                                                        <asp:LinkButton ID="lnkTolCodesAddNewRecordButton" runat="server" Text="Add Tolerance Code"
                                                            CommandName="AddRecord" ToolTip="Add Tolerance Code" OnClientClick="return imgTolCodesAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 70px; vertical-align: top">
                                                        <asp:LinkButton ID="lnkTolCodesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkTolCodesClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 63px; vertical-align: top">
                                                        <asp:LinkButton ID="lnkTolCodesShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkTolCodesShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; text-align: right; width: 20px; vertical-align: top">
                                                        <asp:ImageButton ID="imgTolCodesRefersh" runat="server" ToolTip="Refersh" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgTolCodesRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn" InsertText="Save" UpdateText="Update"
                                                CancelText="Cancel">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="code" FilterControlAltText="Filter code column" AllowSorting="true"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Tolerance Code" AutoPostBackOnFilter="true"
                                                SortExpression="code" UniqueName="code">
                                                <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete">
                                                <HeaderStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <telerik:RadWindow ID="rwTolCodes" runat="server" Modal="true" VisibleStatusbar="false" CenterIfModal="true" Behaviors="Move,Close"
                        Width="430px" Height="120px" KeepInScreenBounds="true" OnClientClose="rwTolCodes_OnClientClose">
                        <ContentTemplate>
                            <table id="tblToleranceCodes" runat="server" style="table-layout: fixed">
                                <tr>
                                    <td style="width: 100px; vertical-align: top">
                                        <asp:Label ID="lblToleranceCodes" runat="server" Text="Tolerance code: "></asp:Label>
                                    </td>
                                    <td style="width: 290px; vertical-align: top">
                                        <telerik:RadTextBox ID="rtbToleranceCodes" runat="server" Width="280px" Style="text-transform: uppercase"
                                            TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" 
                                            MaxLength="60">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandatory" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvToleranceCodes" runat="server" Display="Dynamic" ControlToValidate="rtbToleranceCodes"
                                            ErrorMessage="Please enter Tolerance Code" ForeColor="Red" ValidationGroup="vgTolCodes"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                </tr>
                                <tr>
                                    <td style="width: 120px"></td>
                                    <td style="vertical-align: top">
                                        <telerik:RadButton ID="rbTolCodesSave" runat="server" Text="Save" ValidationGroup="vgTolCodes"
                                            text-align="center" AutoPostBack="false" TabIndex="6" ToolTip="Save" OnClientClicked="rbTolCodesSave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbTolCodesCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            text-align="center" ToolTip="Cancel" TabIndex="7" OnClientClicked="rbTolCodesCancel_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </telerik:RadPageView>
            </telerik:RadMultiPage>
            <asp:HiddenField ID="hfStrTolLevId" runat="server" />
            <asp:HiddenField ID="hfTolCodeId" runat="server" />
        </div>
    </form>
</body>
</html>
