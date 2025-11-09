<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSQuery.aspx.vb" Inherits="_1099_IRSQuery" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmIRSQuery" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIRSQuery" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIRSQuery" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramIRSQuery" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblIRSQuery">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblIRSQuery" LoadingPanelID="ralpIRSQuery" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbIRSPayees" runat="server">
            <script type="text/javascript">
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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgIRSPrints_OnGridCreated(sender, args) {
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
                    var decideHeight = 168;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";

                }

                function rgIRSPrints_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var grid = $find("<%= rgIRSPrints.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?"))
                                args.set_cancel(true);
                        }
                    }
                }

                document.oncontextmenu = function () {
                    return false;
                }

                function ibSaveChanges_OnClientClick() {
                    var grid = $find("<%= rgIRSPrints.ClientID %>");
                    if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        alert("No Changes to save.");
                        return false;
                    }
                    grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                    return false;
                }

                function ibCancelChanges_OnClientClick() {
                    var grid = $find("<%= rgIRSPrints.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    return false;
                }

                function ibRefreshButton_OnClientClick() {
                    var grid = $find("<%= rgIRSPrints.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                }

                function showHideClearFilter_OnClientClick(sender) {
                    var grid = $find("<%= rgIRSPrints.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                }

                function OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }

                function rgIRSPaymentDet_OnGridCreated(sender, args) {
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
                    var decideHeight = 120;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgIRSPaymentDet_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var grid = $find("<%= rgIRSPrints.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?"))
                                args.set_cancel(true);
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblIRSQuery" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgIRSPrints" runat="server" DataSourceID="edsIRSPrints" AllowPaging="true"
                        AllowSorting="true" AllowFilteringByColumn="false" AllowAutomaticUpdates="true"
                        PageSize="10" Width="100%" PagerStyle-AlwaysVisible="true" PagerStyle-Mode="NextPrevAndNumeric"
                        PagerStyle-PageButtonCount="15">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" SaveScrollPosition="true" FrozenColumnsCount="6" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgIRSPrints_OnGridCreated" OnCommand="rgIRSPrints_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="IRS_PRT_ID" DataSourceID="edsIRSPrints"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true" EditMode="Batch" BatchEditingSettings-EditType="Row"
                            BatchEditingSettings-OpenEditingEvent="MouseUp">
                            <BatchEditingSettings EditType="Row" />
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table id="tblCmdItemTemp" width="100%" runat="server">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="width: 75px">
                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 65px" align="right">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                OnClientClick="return ibRefreshButton_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="IRS_PAYERS.PAY_TIN" FilterControlAltText="Filter PAY_TIN column"
                                    HeaderText="Payer TIN" SortExpression="IRS_PAYERS.PAY_TIN" UniqueName="PAYER_TIN"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" ReadOnly="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="IRS_PAYEES.PAYEE_TIN" FilterControlAltText="Filter PAYEE_TIN column"
                                    HeaderText="Payee TIN" SortExpression="IRS_PAYERS.PAYEE_TIN" UniqueName="PAYEE_TIN"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" ReadOnly="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="IRS_YEAR" DataType="System.Int16" FilterControlAltText="Filter IRS_YEAR column"
                                    HeaderText="Year" SortExpression="IRS_YEAR" UniqueName="IRS_YEAR" ReadOnly="true"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="IRS_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter IRS_AMOUNT column"
                                    HeaderText="Amount" SortExpression="IRS_AMOUNT" UniqueName="IRS_AMOUNT" ReadOnly="true"
                                    DataFormatString="{0:n2}" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="CORRECTED" FilterControlAltText="Filter CORRECTED column"
                                    HeaderText="Corrected?" SortExpression="CORRECTED" UniqueName="CORRECTED">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEdCorrected" runat="server" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCorrected" runat="server" Enabled="false" Checked='<%# IIF(Eval("CORRECTED") Is DBNull.Value,"False",IIF(Eval("CORRECTED")="Y","True","False")) %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCorrFlag" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("CORRECTED").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCorrFlag_OnClientSelectedIndexChanged" Width="60px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCorrFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbCorrFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("CORRECTED", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("CORRECTED", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VOID" FilterControlAltText="Filter VOID column"
                                    HeaderText="Void?" SortExpression="VOID" UniqueName="VOID">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEdVoid" runat="server" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbVoid" runat="server" Enabled="false" Checked='<%# IIF(Eval("VOID") Is DBNull.Value,"False",IIF(Eval("VOID")="Y","True","False")) %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbVoidFlag" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("VOID").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbVoidFlag_OnClientSelectedIndexChanged" Width="50px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbVoidFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbVoidFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("VOID", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("VOID", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="IRS_PAYERS.FIRST_PAYER_NAME" FilterControlAltText="Filter IRS_PAYERS.FIRST_PAYER_NAME column"
                                    HeaderText="First Payer Name" SortExpression="IRS_PAYERS.FIRST_PAYER_NAME" ReadOnly="true"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="IRS_PAYERS.FIRST_PAYER_NAME">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="IRS_PAYEES.FIRST_PAYEE_NAME" FilterControlAltText="Filter IRS_PAYEES.FIRST_PAYEE_NAME column"
                                    HeaderText="First Payee Name" SortExpression="IRS_PAYEES.FIRST_PAYEE_NAME" ReadOnly="true"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="IRS_PAYEES.FIRST_PAYEE_NAME">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsIRSPrints" runat="server" Include="IRS_PAYERS,IRS_PAYEES"
                        DefaultContainerName="IRSQueryEntity" EnableFlattening="False" EnableUpdate="True"
                        EntitySetName="IRS_PRINTS">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr runat="server">
                <td>
                    <telerik:RadGrid ID="rgIRSPaymentDet" runat="server" DataSourceID="sdsIRSPymtDet"
                        Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="true"
                        AllowFilteringByColumn="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" FrozenColumnsCount="5" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgIRSPaymentDet_OnGridCreated" OnCommand="rgIRSPaymentDet_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                            DataSourceID="sdsIRSPymtDet">
                            <CommandItemTemplate>
                                <table id="tblCmdPayDet" width="100%" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblPayDet" runat="server" Text="IRS Payment Details"></asp:Label>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 65px" align="right">
                                            <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                OnClientClick="return ibRefreshButton_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="CHK_NUMBER" FilterControlAltText="Filter CHK_NUMBER column"
                                    HeaderText="Check Num" SortExpression="CHK_NUMBER" UniqueName="CHK_NUMBER" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHK_DATE" FilterControlAltText="Filter CHK_DATE column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" HeaderText="Check Date"
                                    SortExpression="CHK_DATE" UniqueName="CHK_DATE" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_AMOUNT" FilterControlAltText="Filter CHECK_AMOUNT column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" HeaderText="Check Amount"
                                    SortExpression="CHECK_AMOUNT" UniqueName="CHECK_AMOUNT" DataFormatString="{0:n2}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CLAIM_REF" FilterControlAltText="Filter CLAIM_REF column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" HeaderText="Claim Ref" SortExpression="CLAIM_REF"
                                    UniqueName="CLAIM_REF">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CLAIM_PAY_AMOUNT" FilterControlAltText="Filter CLAIM_PAY_AMOUNT column"
                                    FilterControlWidth="70%" HeaderText="Claim Amount" SortExpression="CLAIM_PAY_AMOUNT"
                                    UniqueName="CLAIM_PAY_AMOUNT" AutoPostBackOnFilter="true" DataFormatString="{0:n2}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="InsuredSSN" FilterControlAltText="Filter InsuredSSN column"
                                    FilterControlWidth="70%" HeaderText="Insured SSN" SortExpression="InsuredSSN"
                                    UniqueName="INSURED_SSN" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="InsuredName" FilterControlAltText="Filter InsuredName column"
                                    FilterControlWidth="70%" HeaderText="Insured Name" SortExpression="InsuredName"
                                    ReadOnly="true" UniqueName="INSURED_NAME" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PatientName" FilterControlAltText="Filter PatientName column"
                                    FilterControlWidth="70%" HeaderText="Insured Name" SortExpression="PatientName"
                                    ReadOnly="true" UniqueName="PATIENT_NAME" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PLN_TYP_CODE" FilterControlAltText="Filter PLN_TYP_CODE column"
                                    FilterControlWidth="70%" HeaderText="Plan Type" SortExpression="PLN_TYP_CODE"
                                    ReadOnly="true" UniqueName="PLN_TYP_CODE" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsIRSPymtDet" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
	                                        ipd.check_amount
	                                        , ipd.claim_pay_amount
	                                        , cr.chk_number
	                                        , cr.chk_date
	                                        , ch.claim_ref                              
	                                        , ins_pty.fid_ssn                           InsuredSSN
	                                        , ins_pty.name|| ',' || ins_pty.first_name  InsuredName
	                                        , pat_pty.name|| ',' ||pat_pty.first_name   PatientName
	                                        , pt.pln_typ_code	
                                     FROM
	                                        irs_payment_details	ipd
	                                        JOIN check_register	    cr	ON(cr.chk_reg_id = ipd.chk_reg_id)
	                                        JOIN claim_hdrs		    ch	ON(ch.clm_hdr_id = ipd.clm_hdr_id)
	                                        JOIN parties			ins_pty	ON(ins_pty.pty_id = ch.insured_pty_id)
	                                        JOIN parties			pat_pty	ON(pat_pty.pty_id = ch.patient_pty_id)
	                                        LEFT JOIN plan_types	pt	ON(pt.pln_typ_id = ipd.pln_typ_id)
                                      WHERE
	                                        ipd.irs_prt_id = :P_IRS_PRT_ID ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rgIRSPrints" Name="P_IRS_PRT_ID" PropertyName="SelectedValue"
                                DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>                    
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
