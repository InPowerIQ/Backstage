<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReceBankVerification.aspx.vb"
    Inherits="PM_ReceBankVerification" %>

<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .rgCollapse
        {
            background-color: transparent !important;
            border-width: 0px !important;
        }
        .rgExpand
        {
            background-color: transparent !important;
            border-width: 0px !important;
        }
    </style>
</head>
<body>
    <form id="rmReceBankVerify" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReceBankVerify" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReceBankVerify" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReceBankVerify" runat="server" ClientEvents-OnRequestStart="ramReceBankVerify_OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReceBankVerify">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReceBankVerify" LoadingPanelID="ralpReceBankVerify" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceBankVerify" runat="server">
            <script type="text/javascript">

                //Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                // For all textbox controls
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function rgReceipts_GridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    // Updated By Vignesh Babu.S.S on 12-20-2016 to avoid scroll in browser
                    var decidedHt = browserWinHeight - 180;
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgReceipts_GridCreated($find("<%= rgReceipts.ClientID %>"), '');
                }

                //Added confirmation for clicking verify and unverify link button 

                function lnkVerified_OnClientClick(sender, selIndex) {
                    $find("<%= rgReceipts.ClientID%>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    var DocumentNum = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selIndex].getDataKeyValue("document_num");
                    if (!confirm("Are you sure you want to verify this receipt with Doc Num - " + DocumentNum + "?")) {
                        return false;
                    }

                }

                function lnkUnverified_OnClientClick(sender, selIndex) {
                    $find("<%= rgReceipts.ClientID%>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    var DocumentNum = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selIndex].getDataKeyValue("document_num");
                    if (!confirm("Are you sure you want to unverify this receipt with Doc Num - " + DocumentNum + "?")) {
                        return false;
                    }
                }

                function imgbtnAttach_OnClientClick(sender, selIndex) {
                    $find("<%= rgReceipts.ClientID%>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    var hfPMRecID = document.getElementById(sender.id.replace("imgbtnAttach", "hfPMRecID")).value;
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID"
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = hfPMRecID;
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    ucVWAttachments()
                    return false;
                }

                // Modified By Vignesh Babu.S.S on 12-15-2016
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function lnkHdrVerified_OnClientClick(sender, batchDate) {
                    if (confirm("Are you sure you want to verify all the receipts belong to '" + document.getElementById(sender.id.replace("lnkHdrVerified", "lblSchoolValue")).innerHTML + "' group on batch date '" + batchDate + "'?") == false)
                        return false;
                }

                function ramReceBankVerify_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("btnVwAttach") >= 0)
                        args.set_enableAjax(false);
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                // Added By Vignesh Babu.S.S on 12-15-2016 -- Begin
                function rgReceipts_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        rbGetRecord.click();
                    }
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    if ($telerik.$($find("rgReceipts").get_element()).find(".rgFilterRow").length != "0") {
                        var rgRceipts = $find("<%= rgReceipts.ClientId %>");
                        var filterRow = $telerik.$(rgRceipts.get_element()).find(".rgFilterRow");
                        var batch_date = $telerik.findElement(filterRow[0], "pm_rec_bch_date");
                        var ins_carr_name = $telerik.findElement(filterRow[0], "ins_carr_name");
                        var amount = $telerik.findElement(filterRow[0], "amount");
                        var payment_type = $telerik.findElement(filterRow[0], "rcbImaPaymentType");
                        var eraFlag = $telerik.findElement(filterRow[0], "rcbERAFlag");
                        var doc_num = $telerik.findElement(filterRow[0], "document_num");
                        var memo = $telerik.findElement(filterRow[0], "billing_memo");
                        var school = $telerik.findElement(filterRow[0], "grp_name");
                        var group_num = $telerik.findElement(filterRow[0], "grp_num");
                        var carrier_add_1 = $telerik.findElement(filterRow[0], "ins_carr_address_1");
                        var carrier_add_2 = $telerik.findElement(filterRow[0], "ins_carr_address_2");
                        var carrier_state = $telerik.findElement(filterRow[0], "ins_carr_state");
                        var carrier_zip = $telerik.findElement(filterRow[0], "ins_carr_zip");
                        document.getElementById("<%= hfFilterExp.ClientID %>").value = "";
                        document.getElementById("<%= hfFilterExp.ClientID %>").value = batch_date.value + ins_carr_name.value + amount.value + (payment_type.value == "All" ? "" : payment_type.value) + (eraFlag.value == "All" ? "" : eraFlag.value) + doc_num.value + doc_num.value + memo.value + school.value + group_num.value
                                                                             + group_num.value + carrier_add_1.value + carrier_add_2.value + carrier_state.value + carrier_zip.value;
                        if (batch_date.value == "" && ins_carr_name.value == "" && amount.value == "" && payment_type.value == "All" && eraFlag.value == "All" && doc_num.value == "" && memo.value == "" && school.value == "" && group_num.value == "" && carrier_add_1.value == "" && carrier_add_2.value == "" && carrier_state.value == "" && carrier_zip.value == "") {
                            alert("Please enter any one filter criteria.");
                            args.set_cancel(true);
                        }
                    }
                    else {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);

                    }
                }

                function rgReceipts_OnCommand(sender, args) {
                    if (args.get_commandName() == "Filter") {
                        args.set_cancel(true);
                    }
                }
                // Added By Vignesh Babu.S.S on 12-15-2016 -- End

                function imgExpExcel_OnClientClick(sender) {
                    $find("<%= rbExpExcel.ClientID %>").click();
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReceBankVerify" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td style="vertical-align: top; width:120px;">
                    <telerik:RadButton runat="server" ID="rbGetRecord" Text="Get Record (F8)" ToolTip="Get Record (F8)"
                        OnClientClicking="rbGetRecord_OnClientClicking" Width="120px">
                    </telerik:RadButton>
                </td>
                <td style="vertical-align: top;">
                    <asp:ImageButton ID="imgExpExcel" runat="server" ImageUrl="~/Picture/ExpExcel.png"
                        ToolTip="Export to Excel" Width="32px" Height="25px" OnClientClick="return imgExpExcel_OnClientClick(this);" />
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgReceipts" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="true"
                        EnableLinqExpressions="false" AllowFilteringByColumn="true" Width="100%" GroupingEnabled="true"
                        OnKeyDown="rgReceipts_OnKeyDown(event);">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgReceipts_GridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pm_rec_id, document_num, pm_rec_bch_date, ins_carr_name"
                            ClientDataKeyNames="status,document_num,grp_name" Width="100%" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <GroupHeaderTemplate>
                                <asp:Label ID="lblHdrBatchDate" runat="server" Text="Batch Date: "></asp:Label>
                                <asp:Label ID="lblHdrBatchDateValue" runat="server" Text='<%# String.Format("{0:MM-dd-yyyy}",Eval("pm_rec_bch_date")) %>'></asp:Label>
                                <asp:Label ID="lblSchoolValue" runat="server" Text='<%# Eval("grp_name") %>'></asp:Label>&nbsp;&nbsp;
                                <asp:Label runat="server" ID="lblTotal" Text='<%# "Total: " & DirectCast(Container, GridGroupHeaderItem).AggregatesValues("amount") %>'>
                                </asp:Label>&nbsp;&nbsp;
                                <asp:LinkButton ID="lnkHdrVerified" runat="server" Text="Verify All" CommandName="VERIFY_ALL"
                                    ForeColor="Blue"></asp:LinkButton>&nbsp;&nbsp;
                                <asp:Label ID="lblBankInfo" runat="server" Text='<%# "Bank: " & Eval("bank_info") %>'></asp:Label>
                            </GroupHeaderTemplate>
                            <GroupByExpressions>
                                <telerik:GridGroupByExpression>
                                    <GroupByFields>
                                        <telerik:GridGroupByField FieldName="pm_rec_bch_date" SortOrder="Ascending" />
                                    </GroupByFields>
                                    <SelectFields>
                                        <telerik:GridGroupByField FieldName="pm_rec_bch_date" />
                                        <telerik:GridGroupByField FieldName="grp_name" />
                                        <telerik:GridGroupByField FieldName="bank_info" />
                                    </SelectFields>
                                </telerik:GridGroupByExpression>
                                <telerik:GridGroupByExpression>
                                    <GroupByFields>
                                        <telerik:GridGroupByField FieldName="grp_name" />
                                    </GroupByFields>
                                    <SelectFields>
                                        <telerik:GridGroupByField FieldName="grp_name" />
                                        <telerik:GridGroupByField FieldName="amount" Aggregate="Sum" FormatString="{0:C}" />
                                        <telerik:GridGroupByField FieldName="bank_info" />
                                    </SelectFields>
                                </telerik:GridGroupByExpression>
                            </GroupByExpressions>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblReceipt" Font-Bold="true" SkinID="custom" runat="server" Style="vertical-align: top;"></asp:Label>
                                            &nbsp;<asp:CheckBox ID="chkShowVerified" runat="server" Text="Show Verified Only?"
                                                AutoPostBack="true" OnCheckedChanged="chkShowVerified_OnCheckedChanged" />
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status column"
                                    AutoPostBackOnFilter="false" HeaderText="Verified?" SortExpression="status" UniqueName="VERIFIED"
                                    AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkVerified" runat="server" Text="Verify" CommandName="VERIFIED"
                                            ForeColor="Blue" Visible='<%# IIF(Eval("status") = "NEW", "TRUE", "FALSE") %>'></asp:LinkButton>
                                        <asp:LinkButton ID="lnkUnverified" runat="server" Text="Unverify" ForeColor="Blue"
                                            CommandName="NEW" Visible='<%# IIF(Eval("status") = "VERIFIED", "TRUE", "FALSE") %>'></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" Height="18px" />
                                        <asp:HiddenField ID="hfPMRecID" runat="server" Value='<%# Eval("pm_rec_id") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Width="30px" />
                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Batch Date" AllowFiltering="true" AllowSorting="true"
                                    AutoPostBackOnFilter="false" DataField="pm_rec_bch_date" UniqueName="pm_rec_bch_date" SortExpression="pm_rec_bch_date"
                                    FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblBatchDate" runat="server" SkinID="NoBold" Text='<%# Eval("pm_rec_bch_date","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_name" FilterControlAltText="Filter ins_carr_name column"
                                    AutoPostBackOnFilter="false" HeaderText="Carrier Name" SortExpression="ins_carr_name"
                                    UniqueName="ins_carr_name" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("ins_carr_name") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="PostEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="amount" DataType="System.Decimal" FilterControlAltText="Filter amount column"
                                    AutoPostBackOnFilter="false" HeaderText="Amount" SortExpression="amount" UniqueName="amount"
                                    FilterControlWidth="80%" Aggregate="Sum">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmount" runat="server" text='<%# Bind("amount") %>'
                                            Width="80%" MaxLength="15" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            <NumberFormat DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ErrorMessage="Please enter Amount"
                                            Display="Dynamic" ControlToValidate="rntbAmount" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("amount")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                    AutoPostBackOnFilter="false" HeaderText="Payment Type" SortExpression="payment_type"
                                    UniqueName="payment_type" FilterControlWidth="80%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbImaPaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                                <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                                <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                                <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                                <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                                <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                                <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                                <telerik:RadComboBoxItem runat="server" Text="CREDITCARD" Value="CREDITCARD" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayementType" runat="server" SkinID="NoBold" Text='<%# Eval("payment_type") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="era_flag" FilterControlAltText="Filter era_flag column"
                                    AutoPostBackOnFilter="false" HeaderText="ERA?" SortExpression="era_flag" UniqueName="era_flag"
                                    AllowFiltering="true" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbERAFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("era_flag").CurrentFilterValue %>'
                                            Width="50px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEraFlag" runat="server" Checked='<%# IIF(Eval("era_flag")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="document_num" FilterControlAltText="Filter document_num column"
                                    AutoPostBackOnFilter="false" HeaderText="Doc Num" SortExpression="document_num"
                                    UniqueName="document_num" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDocumentNum" runat="server" SkinID="NoBold" Text='<%# Eval("document_num") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="billing_memo" FilterControlAltText="Filter billing_memo column"
                                    HeaderText="Memo" SortExpression="billing_memo" UniqueName="billing_memo" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilling" runat="server" SkinID="NoBold" Text='<%# Eval("billing_memo") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                    HeaderText="School" SortExpression="grp_name" UniqueName="grp_name" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("grp_name") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                    HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("grp_num") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_address_1" FilterControlAltText="Filter ins_carr_address_1  column"
                                    HeaderText="Carrier Address 1" SortExpression="ins_carr_address_1" UniqueName="ins_carr_address_1"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddr1" runat="server" Wrap="true" SkinID="NoBold" Text='<%# Eval("ins_carr_address_1") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_address_2" FilterControlAltText="Filter ins_carr_address_2 column"
                                    HeaderText="Carrier Address 2" SortExpression="ins_carr_address_2" UniqueName="ins_carr_address_2"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddr2" runat="server" SkinID="NoBold" Wrap="true" Text='<%# Eval("ins_carr_address_2") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_city" FilterControlAltText="Filter ins_carr_city column"
                                    HeaderText="Carrier City" SortExpression="ins_carr_city" UniqueName="ins_carr_city"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCity" runat="server" SkinID="NoBold" Text='<%# Eval("ins_carr_city") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="180px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_state" FilterControlAltText="Filter ins_carr_state column"
                                    HeaderText="Carrier State" SortExpression="ins_carr_state" UniqueName="ins_carr_state"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblstate" runat="server" SkinID="NoBold" Text='<%# Eval("ins_carr_state") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="70px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ins_carr_zip" FilterControlAltText="Filter ins_carr_zip column"
                                    HeaderText="Carrier Zip" SortExpression="ins_carr_zip" UniqueName="ins_carr_zip"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblzip" runat="server" SkinID="NoBold" Text='<%# Eval("ins_carr_zip") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsReceiptBankVerify" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                    <asp:HiddenField ID="hfRowSelect" runat="server" />
                    <asp:HiddenField ID="hfERAFlag" runat="server" />
                    <asp:HiddenField ID="hfpayment_type" runat="server" />
                    <asp:HiddenField ID="hfFilterExp" runat="server" />
                    <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbExpExcel" runat="server" UseSubmitBehavior="false" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
