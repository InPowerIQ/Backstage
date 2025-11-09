<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceiptAllocation.aspx.vb"
    Inherits="Account_FlexReceiptAllocation" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RightAlign
        {
            text-align: right;
        }
    </style>
</head>
<body>
    <form id="frmFlexRecAlloc" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexReceipts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmFlexReceipts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramFlexReceipts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFlexReceipts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFlexReceipts" LoadingPanelID="ralpFlexReceipts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
            <script type="text/javascript">
                var amt = 0;
                var AmtChgFlag = "N", alertFlag = "YES";

                function imgFind_OnClientClick(sender) {
                    ucSearchGroup("", "N");
                    return false;
                }

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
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
                
                function rgFlexReceipts_OnGridCreated(sender, args) {                   
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 120;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";

                    if (sender != null) {
                        if ($find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgFlexReceipts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgFlexReceipts_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (document.getElementById("<%=hfGrpID.ClientID %>").value == "" && $find("<%= rdpBatchDate.ClientID%>").get_selectedDate() == null && $find("<%= rntbRecAmount.ClientID%>").get_value() == "" && $find("<%= rtbDocNum.ClientID%>").get_value() == "") {
                            alert("Please select/enter Filter value");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgAllocations_OnGridCreated(sender, args) {                   
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 100;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = 45 + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function RecInsert_Click(sender) {                  

                    if ($find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select/enter Filter value");
                    }
                    else {
                        $find("<%=rgAllocations.ClientID %>").get_masterTableView().fireCommand("InitInsert", "");
                    }
                    return false;
                }

                function ibSaveChanges_OnClientClick() {
                    var grid = $find("<%=rgAllocations.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        if (document.getElementById("<%=hfAmt.ClientID %>").value != $find("<%=rntbTotal.ClientID %>").get_value()) {
                            alert("Total must match");
                            return false;
                        }
                        else {
                            grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                        }
                    }
                    else {
                        alert("No Changes to save.");
                        return false;
                    }
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    $find("<%=rntbTotal.ClientID %>").set_value(document.getElementById("<%=hfAmt.ClientID %>").value);
                    var grid = $find("<%= rgAllocations.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    return false;
                }

                function rntbAmount_OnBlur(sender, args) {
                    var AllocAmt = 0;
                    if (sender.get_value() == "") {
                        sender.set_value(0);
                    }
                    var rgAllocations = $find("<%=rgAllocations.ClientID %>");
                    if (AmtChgFlag == "Y") {
                        if (rgAllocations != null) {
                            if (rgAllocations.get_masterTableView().get_dataItems().length != 0) {
                                for (var i = 0; i < rgAllocations.get_masterTableView().get_dataItems().length; i++) {
                                    var row = rgAllocations.get_masterTableView().get_dataItems()[i];
                                    var FlxRecAllocID_Cell = row.get_cell("FLX_REC_ALL_ID");
                                    var FlxRecAllocID_CellValue = rgAllocations.get_batchEditingManager().getCellValue(FlxRecAllocID_Cell);
                                    if (FlxRecAllocID_CellValue == null) {
                                        var amount_Cell = row.get_cell("AMOUNT");
                                        var amount_CellValue = rgAllocations.get_batchEditingManager().getCellValue(amount_Cell);

                                        if (i == 0) {
                                            if (sender.get_value() == "")
                                                AllocAmt = parseFloat(AllocAmt) + 0;
                                            else
                                                AllocAmt = parseFloat(AllocAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                        else {
                                            if (amount_CellValue == "")
                                                AllocAmt = parseFloat(AllocAmt) + 0;
                                            else
                                                AllocAmt = parseFloat(AllocAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                    }

                                }
                                amt = AllocAmt;
                                $find("<%=rntbTotal.ClientID %>").set_value(AllocAmt);
                            }
                        }
                    }
                }

                function rgAllocations_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "AMOUNT") {
                        if (AmtChgFlag == "N") {
                            AmtChgFlag = "Y";
                        }
                        rntbAmount = $telerik.findElement(args.get_cell(), "rntbAmount");

                        if ($find(rntbAmount.id).get_value() == "") {
                            $find(rntbAmount.id).set_value("0");
                        }
                    }
                }

                function rgAllocations_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "AMOUNT") {
                        AmtChgFlag = "Y";
                        var AllocAmt = 0;
                        var rgAllocations = $find("<%=rgAllocations.ClientID %>");
                        if (AmtChgFlag == "Y") {
                            if (rgAllocations != null) {
                                if (rgAllocations.get_masterTableView().get_dataItems().length != 0) {
                                    for (var i = 0; i < rgAllocations.get_masterTableView().get_dataItems().length; i++) {
                                        var row = rgAllocations.get_masterTableView().get_dataItems()[i];
                                        var FlxRecAllocID_Cell = row.get_cell("FLX_REC_ALL_ID");
                                        var FlxRecAllocID_CellValue = rgAllocations.get_batchEditingManager().getCellValue(FlxRecAllocID_Cell);
                                        if (FlxRecAllocID_CellValue == null) {
                                            var amount_Cell = row.get_cell("AMOUNT");
                                            var amount_CellValue = rgAllocations.get_batchEditingManager().getCellValue(amount_Cell);
                                            if (amount_CellValue == "")
                                                AllocAmt = parseFloat(AllocAmt) + 0;
                                            else
                                                AllocAmt = parseFloat(AllocAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                    }
                                    amt = AllocAmt;
                                    $find("<%=rntbTotal.ClientID %>").set_value(AllocAmt);
                                    AmtChgFlag = "N";
                                }
                            }
                        }
                    }
                }

                function rgAllocations_OnRowDeleted(sender, args) {
                    var AllocAmt = 0;
                    var rgAllocations = $find("<%=rgAllocations.ClientID %>");
                    if (rgAllocations != null) {
                        if (rgAllocations.get_masterTableView().get_dataItems().length != 0) {
                            for (var i = 0; i < rgAllocations.get_masterTableView().get_dataItems().length; i++) {
                                var row = rgAllocations.get_masterTableView().get_dataItems()[i];
                                var FlxRecAllocID_Cell = row.get_cell("FLX_REC_ALL_ID");
                                var FlxRecAllocID_CellValue = rgAllocations.get_batchEditingManager().getCellValue(FlxRecAllocID_Cell);
                                if (FlxRecAllocID_CellValue == null) {
                                    var amount_Cell = row.get_cell("AMOUNT");
                                    var amount_CellValue = rgAllocations.get_batchEditingManager().getCellValue(amount_Cell);
                                    if (amount_CellValue == "")
                                        AllocAmt = parseFloat(AllocAmt) + 0;
                                    else
                                        AllocAmt = parseFloat(AllocAmt) + parseFloat(numberFormat(amount_CellValue));
                                }
                            }
                            amt = AllocAmt;
                            $find("<%=rntbTotal.ClientID %>").set_value(AllocAmt);
                        }
                    }
                }

                function DeleteAlloc_Click(sender, Amount) {
                    var grid = $find("<%=rgAllocations.ClientID %>");
                    var amount = document.getElementById("<%=hfAmt.ClientID %>").value;
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        alert("There are unsaved changes. Please save or cancel the changes.");
                        return false;
                    }
                    else if (amount != ($find("<%=rntbTotal.ClientID %>").get_value() - Amount)) {
                        alert("Total must match");
                        $find("<%=rntbTotal.ClientID %>").set_value(amount);
                        return false;
                    }
                    else {
                        if (confirm("Are you sure you want to delete ?") == false) {
                            return false;
                        }
                    }
                    $find("<%=rntbTotal.ClientID %>").set_value(amount);
                }

                function numberFormat(currency) {
                    var curr = currency.toString().split(".");
                    var number = curr[0].replace(/[^0-9]/g, '');
                    if (curr[0].indexOf("-") != -1)
                        number = "-" + number;
                    if (curr[1] != undefined)
                        return number + "." + curr[1];
                    else
                        return number;
                }

                function rgChkBatSplit_OnGridCreated(sender, args) {                    
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 90;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbPlans_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GrpID"] = $find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                }

                function rcbPlans_OnClientDropDownClosed(sender, args) {
                    var lblEffDate = document.getElementById(sender.get_id().replace("PLN_NUM_rcbPlans", "EFFECTIVE_DATE_lblEffectiveDate"));
                    var lblTermDate = document.getElementById(sender.get_id().replace("PLN_NUM_rcbPlans", "TERMINATION_DATE_lblTerminationDate"));
                    var rtbPlnID = $find(sender.get_id().replace("PLN_NUM_rcbPlans", "PLN_ID_rtbPlnID"));
                    if (sender.get_highlightedItem() != null) {
                        lblEffDate.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("effective_date");
                        lblTermDate.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("termination_date");
                        rtbPlnID.set_value(sender.get_highlightedItem().get_value());
                    }
                    else {
                        lblEffDate.innerHTML = "";
                        lblTermDate.innerHTML = "";
                        rtbPlnID.set_value("");
                    }
                }

                function rcbPlans_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    return false;
                                }
                            }
                        }
                    }
                }              

                function rcbChkBat_OnClientItemsRequesting(sender, args) {
                    if ($find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_dataItems().length == "0") {
                        alert("Please select/enter Filter value");
                        args.set_cancel(true);
                    }
                    else {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["GrpID"] = $find("<%= rgFlexReceipts.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                    }
                }

                function rcbChkBat_SelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("chk_bat_id"));
                        document.getElementById("<%=hfChkBatID.ClientID %>").value = args.get_item().get_attributes().getAttribute("chk_bat_id");
                    }
                }
                
                function rcbChkBat_OnClientBlur(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfChkBatID.ClientID %>").value = "";
                    }
                }

                function rbGetSplit_OnClientClicking(sender, args) {
                    var grid = $find("<%= rgAllocations.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            args.set_cancel(true);
                    }
                    else {
                        if (document.getElementById("<%=hfChkBatID.ClientID %>").value == "") {
                            alert("Please select a Check Batch");
                            $find("<%=rgChkBatSplit.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                            $find("<%=rgChkBatSplit.ClientID %>").get_masterTableView().set_dataSource(new Array());
                            $find("<%=rgChkBatSplit.ClientID %>").get_masterTableView().dataBind();
                            args.set_cancel(true);
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function rbGetReceipts_OnClientClicking(sender, args) {
                    if (document.getElementById("<%=hfGrpID.ClientID %>").value == "" && $find("<%= rdpBatchDate.ClientID%>").get_selectedDate() == null && $find("<%= rntbRecAmount.ClientID%>").get_value() == "" && $find("<%= rtbDocNum.ClientID%>").get_value() == "") {
                        alert("Please select/enter Filter value");
                        args.set_cancel(true);
                    }
                    var grid = $find("<%= rgAllocations.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFlexReceipts" runat="server" width="100%" style="table-layout: fixed;
            white-space: nowrap;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblSetUpGrp" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblRecBchDate" runat="server" Text="Rec Bch Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblAmount" runat="server" Text="Amount"></asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblDocNum" runat="server" Text="Document Num"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpBatchDate" runat="server" AutoPostBack="false" Width="100px">
                                    <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <telerik:RadNumericTextBox ID="rntbRecAmount" NumberFormat-DecimalDigits="2" runat="server"
                                    TabIndex="3" MaxLength="12" EnabledStyle-HorizontalAlign="Right" Width="120px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDocNum" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="120px" MaxLength="20">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetReceipts" runat="server" Text="Get Receipts" TabIndex="5"
                                    OnClientClicking="rbGetReceipts_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="width: 100%">
                    <table runat="server" style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgFlexReceipts" runat="server" HeaderStyle-Font-Bold="true"
                                    AllowSorting="True" AllowFilteringByColumn="false" GroupingSettings-CaseSensitive="false"
                                    PageSize="10" Width="100%" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageButtonCount="15">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" SaveScrollPosition="true" FrozenColumnsCount="4" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgFlexReceipts_OnGridCreated" OnCommand="rgFlexReceipts_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="FlxRecID,Amount" ClientDataKeyNames="GrpID"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblQueryFlxReceipts" runat="server" Text="Flex Receipts"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkQueShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgQueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            No Flex Receipts records to Display.
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="FlxRecID" FilterControlAltText="Filter FlxRecID column"
                                                AutoPostBackOnFilter="true" HeaderText="" SortExpression="FlxRecID" UniqueName="FlxRecID"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="0%" Visible="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                                <ItemTemplate>
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="GrpID" FilterControlAltText="Filter GrpID column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp ID" SortExpression="GrpID" UniqueName="GrpID"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="0%">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpNum" DataType="System.String" FilterControlAltText="Filter GrpNum column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp Num" SortExpression="GrpNum" UniqueName="GrpNum"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp Name" SortExpression="GrpName" UniqueName="GrpName"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="RecBchDate" HeaderText="Rec Bch Date" DataFormatString="{0:MM-dd-yyyy}"
                                                FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                PickerType="None" SortExpression="RecBchDate" FilterDateFormat="MM-dd-yyyy"
                                                UniqueName="RecBchDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                FilterControlWidth="70%" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DocNum" FilterControlAltText="Filter DocNum column"
                                                AutoPostBackOnFilter="true" HeaderText="Document Num" SortExpression="DocNum"
                                                UniqueName="DocNum" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReceiptType" FilterControlAltText="Filter ReceiptType column"
                                                AutoPostBackOnFilter="true" HeaderText="Receipt Type" SortExpression="ReceiptType"
                                                UniqueName="ReceiptType" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFilReceiptType" runat="server" Width="100px" MarkFirstMatch="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ReceiptType").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbFilReceiptType_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CASH" Value="CASH" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbReceiptType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbFilReceiptType_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ReceiptType", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ReceiptType", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Memo" FilterControlAltText="Filter Memo column"
                                                AutoPostBackOnFilter="true" HeaderText="Memo" SortExpression="Memo" UniqueName="Memo"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Batch Description" SortExpression="Description"
                                                UniqueName="Description" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="400px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="400px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter RepLocCode column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Rep Loc Code" SortExpression="RepLocCode"
                                                UniqueName="RepLocCode" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Location" FilterControlAltText="Filter Location column"
                                                CurrentFilterFunction="StartsWith" HeaderText="Location" SortExpression="Location"
                                                UniqueName="Location" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                    <HeaderStyle Font-Bold="True" />
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsFlexReceipts" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="width: 100%">
                    <table runat="server" style="white-space: nowrap;" width="100%">
                        <tr>
                            <td valign="top" style="width: 50%">
                                <table runat="server" width="95%" style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAllocations" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="false"
                                                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                DataSourceID="edsAllocations" AllowFilteringByColumn="false" Width="100%" GridLines="None"
                                                CellSpacing="0">
                                                <ValidationSettings ValidationGroup="vgAllocations" />
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <ClientEvents OnGridCreated="rgAllocations_OnGridCreated" OnBatchEditOpened="rgAllocations_OnBatchEditOpened"
                                                        OnBatchEditClosed="rgAllocations_OnBatchEditClosed" OnRowDeleted="rgAllocations_OnRowDeleted" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="FLX_REC_ALL_ID,AMOUNT"
                                                    EditMode="Batch" ClientDataKeyNames="AMOUNT">
                                                    <BatchEditingSettings EditType="Row" />
                                                    <CommandItemSettings ShowRefreshButton="true" />
                                                    <CommandItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                        OnClientClick="return RecInsert_Click(this);" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Allocation" OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 10px;">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                        OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="padding-left: 10px;">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No records to display.
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="FLX_REC_ALL_ID" HeaderText="" SortExpression="FLX_REC_ALL_ID"
                                                            UniqueName="FLX_REC_ALL_ID" Visible="false">
                                                            <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                            <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                                            <ItemTemplate>
                                                            </ItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DATE_OF_SERVICE" DataType="System.DateTime"
                                                            HeaderText="DOS" SortExpression="DATE_OF_SERVICE" UniqueName="DOS">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpDOS" runat="server" DbSelectedDate='<%# Bind("DATE_OF_SERVICE","{0:MM-dd-yyyy}")%>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="diDOS" runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:RequiredFieldValidator ID="rfvDOS" runat="server" ControlToValidate="rdpDOS"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgAllocations">Please select Date of Service</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDOS" runat="server" Text='<%# Eval("DATE_OF_SERVICE","{0:MM-dd-yyyy}") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" HeaderText="Amount"
                                                            SortExpression="AMOUNT" UniqueName="AMOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" Text='<%#Bind("AMOUNT","{0:n2}") %>' Width="80px"
                                                                    runat="server" MaxLength="9" Style="text-align: right" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <ClientEvents OnBlur="rntbAmount_OnBlur" />
                                                                    <EnabledStyle CssClass="RightAlign" />
                                                                </telerik:RadNumericTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAmount" runat="server" Text='<%#Eval("AMOUNT","{0:n2}") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                                            <ItemStyle HorizontalAlign="Right" Width="20%" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PLANS.PLN_NUM" HeaderText="Plans" SortExpression="PLANS.PLN_NUM"
                                                            UniqueName="PLN_NUM">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPlans" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                                    Width="90%" DropDownWidth="600px" EnableLoadOnDemand="true" DataValueField="pln_id"
                                                                    AllowCustomText="true" TabIndex="13" MarkFirstMatch="true" DataTextField="pln_num"
                                                                    Text='<%#Bind("PLN_ID") %>' ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                                                    HighlightTemplatedItems="true" OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="rcbPlans_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 300px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                         #= Attributes.pln_num #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                       #= Attributes.effective_date #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                        #= Attributes.termination_date #
                                                                 </td>
                                                                  <td align="left" style="width: 300px;">
                                                                       #= Attributes.description #
                                                                  </td>
                                                            </tr>
                                                        </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetPlans">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPlanNum" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="20%" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="20%" HorizontalAlign="Left" VerticalAlign="top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PLN_ID" FilterControlAltText="Filter TemplateColumn5 column"
                                                            HeaderText="" UniqueName="PLN_ID" Visible="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPlnID" runat="server">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPlnID" runat="server" Text='<%# Eval("PLN_ID") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PLANS.EFFECTIVE_DATE" DataType="System.DateTime"
                                                            HeaderText="Eff Date" SortExpression="PLANS.EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PLANS.TERMINATION_DATE" DataType="System.DateTime"
                                                            HeaderText="Term Date" SortExpression="PLANS.TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblTerminationDate" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTerminationDate" runat="server" Text='<%# Eval("PLANS.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAlloc"
                                                            ConfirmText="Are you sure you want to delete ?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAllocations" runat="server" DefaultContainerName="AccFlexReceipts"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="FLEX_RECEIPT_ALLOCATIONS" Include="PLANS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                                <table width="35%">
                                    <tr align="right">
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbTotal" runat="server" Width="35%" Style="text-align: right;"
                                                MaxLength="9" Enabled="false" DataFormatString="{0:n2}">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" style="width: 40%">
                                <table runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCheckBatch" runat="server" Text="Check Batch"></asp:Label>
                                            <telerik:RadComboBox ID="rcbChkBat" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                Width="150px" DropDownWidth="600px" EnableLoadOnDemand="true" DataValueField="chk_bat_id"
                                                MarkFirstMatch="true" DataTextField="chk_bat_id" Text='<%#Bind("CHK_BAT_ID") %>'
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                                OnClientItemsRequesting="rcbChkBat_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbChkBat_SelectedIndexChanged"
                                                OnClientItemsRequested="rcbPlans_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientBlur="rcbChkBat_OnClientBlur">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblBatch" runat="server" Text="Batch"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 300px;">
                                                                <asp:Label ID="lblBatName" runat="server" Text="Batch Name"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblDate" runat="server" Text="Date">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                         #= Attributes.chk_bat_id #
                                                                 </td>
                                                                 <td align="left" style="width: 300px;">
                                                                       #= Attributes.batch_name #
                                                                 </td>
                                                                 <td align="left" style="width: 100px;">
                                                                        #= Attributes.batch_date #
                                                                 </td>                                                                 
                                                            </tr>
                                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetCheckBatches">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <telerik:RadButton ID="rbGetSplit" runat="server" Text="Get Split" ToolTip="Enter value for Get Split"
                                                OnClientClicking="rbGetSplit_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table runat="server" width="100%" style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgChkBatSplit" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="True"
                                                GroupingSettings-CaseSensitive="false" Width="100%" GridLines="None" CellSpacing="0"
                                                AllowFilteringByColumn="false">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgChkBatSplit_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top">
                                                    <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" />
                                                    <CommandItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblTitle" runat="server" Text="Check Batch Split"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="EffDate" FilterControlAltText="Filter EffDate column"
                                                            HeaderText="Eff Date" SortExpression="EffDate" UniqueName="EffDate" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="TermDate" FilterControlAltText="Filter TermDate column"
                                                            HeaderText="Term Date" SortExpression="TermDate" UniqueName="TermDate" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                                            SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n2}">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsCheckBatches" runat="server" ProviderName="System.Data.OracleClient">
                                            </asp:SqlDataSource>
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
                    <asp:HiddenField ID="hfFlxRecID" runat="server" />
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfChkBatID" runat="server" />
                    <asp:HiddenField ID="hfAmt" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
