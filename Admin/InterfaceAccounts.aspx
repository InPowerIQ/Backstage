<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InterfaceAccounts.aspx.vb"
    Inherits="Admin_InterfaceAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmInterfaceAccounts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmInterfaceAccounts" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInterfaceAccounts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramInterfaceAccounts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblINterfaceAccounts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblINterfaceAccounts" LoadingPanelID="ralpInterfaceAccounts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <style id="divStyle" runat="server">
            #tblINterfaceAccounts
            {
                table-layout: fixed !important;
            }
        </style>
        <telerik:RadScriptBlock ID="rsbinterfaceAccounts" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgInterfaceAccounts_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (450 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (450 * 0.67) + "px";
                    }
                    if ($find("<%= rgInterfaceAccounts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgInterfaceAccounts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rtb5500Agg_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }

               
                                  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblINterfaceAccounts" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgInterfaceAccounts" runat="server" CellSpacing="0" DataSourceID="edsInterfaceAccounts"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" AllowSorting="True" Width="100%">
                        <ValidationSettings ValidationGroup="vgInterfaceAccounts" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" FrozenColumnsCount="2" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgInterfaceAccounts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="INT_ACC_ID" DataSourceID="edsInterfaceAccounts"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" />
                            <RowIndicatorColumn Visible="True" FilterControlAltText="filter RowIndicator Column">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True" FilterControlAltText="filter ExpandCollapse Column">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Interface Account"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GL_ACCOUNT" FilterControlAltText="Filter GL_ACCOUNT column"
                                    HeaderText="Gl Account" SortExpression="GL_ACCOUNT" UniqueName="GL_ACCOUNT" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGlAccount" runat="server" Text='<%# Eval("GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbGlAccount" runat="server" MaxLength="20" Width="90%" Text='<%# Bind("GL_ACCOUNT") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGlAccount" runat="server" ControlToValidate="rtbGlAccount"
                                            TabIndex="1" ErrorMessage="Please enter Gl Account" ForeColor="Red" ValidationGroup="vgInterfaceAccounts"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("GL_ACCOUNT") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="150px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    AndCurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Resize="None"
                                            TabIndex="2" Text='<%# Bind("DESCRIPTION") %>' Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDsceImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgInterfaceAccounts"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADJUST_PENNY_FLAG" FilterControlAltText="Filter ADJUST_PENNY_FLAG column"
                                    HeaderText="Adjust Penny?" SortExpression="ADJUST_PENNY_FLAG" UniqueName="ADJUST_PENNY_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAdjustPenny" runat="server" Checked='<%# IIF(Eval("ADJUST_PENNY_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbAdjustPenny" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAdjustPenny" runat="server" Checked='<%# IIF(Eval("ADJUST_PENNY_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDH_ALLOWANCE_FLAG" FilterControlAltText="Filter EDH_ALLOWANCE_FLAG column"
                                    HeaderText="EDH Allow?" SortExpression="EDH_ALLOWANCE_FLAG" UniqueName="EDH_ALLOWANCE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbEDHAllow" runat="server" Checked='<%# IIF(Eval("EDH_ALLOWANCE_FLAG")="Y","True","False") %>'
                                            TabIndex="4" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbEDHAllow" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbEDHAllow" runat="server" Checked='<%# IIF(Eval("EDH_ALLOWANCE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PPO_FEE_FLAG" FilterControlAltText="Filter PPO_FEE_FLAG column"
                                    HeaderText="PPO Fee?" SortExpression="PPO_FEE_FLAG" UniqueName="PPO_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbPPOFee" runat="server" Checked='<%# IIF(Eval("PPO_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="5" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbPPOFee" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbPPOFee" runat="server" Checked='<%# IIF(Eval("PPO_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TECH_FEE_FLAG" FilterControlAltText="Filter TECH_FEE_FLAG column"
                                    HeaderText="TECH Fee?" SortExpression="TECH_FEE_FLAG" UniqueName="TECH_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbTECHFee" runat="server" Checked='<%# IIF(Eval("TECH_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbTECHFee" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbTECHFee" runat="server" Checked='<%#IIF(Eval("TECH_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CARRIER_FEE_FLAG" FilterControlAltText="Filter CARRIER_FEE_FLAG column"
                                    HeaderText="Carrier Fee?" SortExpression="CARRIER_FEE_FLAG" UniqueName="CARRIER_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbCarrierFee" runat="server" Checked='<%# IIF(Eval("CARRIER_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="7" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbCarrierFee" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbCarrierFee" runat="server" Checked='<%# IIF(Eval("CARRIER_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IAC_FEE_FLAG" FilterControlAltText="Filter IAC_FEE_FLAG column"
                                    HeaderText="IAC Fee?" SortExpression="IAC_FEE_FLAG" UniqueName="IAC_FEE_FLAG"
                                    FilterControlWidth="50%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbIACFee" runat="server" Checked='<%# IIF(Eval("IAC_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbIACFee" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbIACFee" runat="server" Checked='<%#IIF(Eval("IAC_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMC_ALLOWANCE_FLAG" FilterControlAltText="Filter AMC_ALLOWANCE_FLAG column"
                                    HeaderText="AMC Allow?" SortExpression="AMC_ALLOWANCE_FLAG" UniqueName="AMC_ALLOWANCE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbAMCAllow" runat="server" Checked='<%# IIF(Eval("AMC_ALLOWANCE_FLAG")="Y","True","False") %>'
                                            TabIndex="9" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbAMCAllow" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbAMCAllow" runat="server" Checked='<%#  IIF(Eval("AMC_ALLOWANCE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MGU_FEE_FLAG" FilterControlAltText="Filter MGU_FEE_FLAG column"
                                    HeaderText="MGU Fee?" SortExpression="MGU_FEE_FLAG" UniqueName="MGU_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbMGUFee" runat="server" Checked='<%#  IIF(Eval("MGU_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="10" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbMGUFee" runat="server" TabIndex="10" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbMGUFee" runat="server" Checked='<%# IIF(Eval("MGU_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RESERVE_FLAG" FilterControlAltText="Filter RESERVE_FLAG column"
                                    HeaderText="Reserve Amt" SortExpression="RESERVE_FLAG" UniqueName="RESERVE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbReverseAmt" runat="server" Checked='<%# IIF(Eval("RESERVE_FLAG")="Y","True","False") %>'
                                            onclick="alert('Field is protected against update.'); return false;" TabIndex="11" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbReverseAmt" runat="server" TabIndex="11" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbReverseAmt" runat="server" Checked='<%# IIF(Eval("RESERVE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAX_FLAG" FilterControlAltText="Filter TAX_FLAG column"
                                    HeaderText="Tax?" SortExpression="TAX_FLAG" UniqueName="TAX_FLAG" FilterControlWidth="50%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbTax" runat="server" Checked='<%# IIF(Eval("TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="12" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbTax" runat="server" TabIndex="12" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbTax" runat="server" Checked='<%# IIF(Eval("TAX_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle Font-Bold="False" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COBRA_ADMIN_FEE_FLAG" FilterControlAltText="Filter COBRA_ADMIN_FEE_FLAG column"
                                    HeaderText="Cobra Admin?" SortExpression="COBRA_ADMIN_FEE_FLAG" UniqueName="COBRA_ADMIN_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbCobraAdmin" runat="server" Checked='<%# IIF(Eval("COBRA_ADMIN_FEE_FLAG")="Y","True","False") %>'
                                            onclick="alert('Field is protected against update.'); return false;" TabIndex="13" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbCobraAdmin" runat="server" TabIndex="13" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbCobraAdmin" runat="server" Checked='<%# IIF(Eval("COBRA_ADMIN_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IRS_5500_FEE_FLAG" FilterControlAltText="Filter IRS_5500_FEE_FLAG column"
                                    HeaderText="5500 Fee?" SortExpression="IRS_5500_FEE_FLAG" UniqueName="IRS_5500_FEE_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="Cb5500Fee" runat="server" Checked='<%# IIF(Eval("IRS_5500_FEE_FLAG")="Y","True","False") %>'
                                            TabIndex="14" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="Cb5500Fee" runat="server" TabIndex="14" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="Cb5500Fee" runat="server" Checked='<%# IIF(Eval("IRS_5500_FEE_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IRS_5500_COMMISSION_FLAG" FilterControlAltText="Filter IRS_5500_COMMISSION_FLAG column"
                                    HeaderText="5500 Comm?" SortExpression="IRS_5500_COMMISSION_FLAG" UniqueName="IRS_5500_COMMISSION_FLAG"
                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="Cb5500Comm" runat="server" Checked='<%# IIF(Eval("IRS_5500_COMMISSION_FLAG")="Y","True","False") %>'
                                            TabIndex="15" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="Cb5500Comm" runat="server" TabIndex="15" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="Cb5500Comm" runat="server" Checked='<%# IIF(Eval("IRS_5500_COMMISSION_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IRS_5500_AGG_SPEC" FilterControlAltText="Filter IRS_5500_AGG_SPEC column"
                                    HeaderText="5500 Agg/Spec" SortExpression="IRS_5500_AGG_SPEC" UniqueName="IRS_5500_AGG_SPEC"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rtb5500Agg" runat="server" SelectedValue='<%# Bind("IRS_5500_AGG_SPEC") %>'
                                            TabIndex="16" Width="90px" DropDownWidth="90px" EmptyMessage="Select" MarkFirstMatch="true"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rtb5500Agg_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                                                <telerik:RadComboBoxItem runat="server" Text="AGGREGATE" Value="A" />
                                                <telerik:RadComboBoxItem runat="server" Text="SPECIFIC" Value="S" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lbl500Agg" runat="server" SkinID="NoBold" Text='<%# IIF(Eval("IRS_5500_AGG_SPEC")="A","AGGREGATE",IIF(Eval("IRS_5500_AGG_SPEC")="S","SPECIFIC","")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ESCROW_FLAG" FilterControlAltText="Filter ESCROW_FLAG column"
                                    HeaderText="Escrow?" SortExpression="ESCROW_FLAG" UniqueName="ESCROW_FLAG" FilterControlWidth="50%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbEscrow" runat="server" Checked='<%# IIF(Eval("ESCROW_FLAG")="Y","True","False") %>'
                                            TabIndex="17" onclick="alert('Field is protected against update.'); return false;" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbEscrow" runat="server" TabIndex="17" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbEscrow" runat="server" Checked='<%# IIF(Eval("ESCROW_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="GL_ACCOUNT" ConfirmTextFormatString="Are you sure want to delete the Interface Account - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsInterfaceAccounts" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="INTERFACE_ACCOUNTS" OrderBy="it.GL_ACCOUNT" OnInserting="edsInterfaceAccounts_CUDFunction"
                        OnUpdating="edsInterfaceAccounts_CUDFunction">
                        <InsertParameters>
                            <asp:Parameter Name="ADJUST_PENNY_FLAG" DbType="String" />
                            <asp:Parameter Name="EDH_ALLOWANCE_FLAG" DbType="String" />
                            <asp:Parameter Name="PPO_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="TECH_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="CARRIER_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IAC_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="AMC_ALLOWANCE_FLAG" DbType="String" />
                            <asp:Parameter Name="MGU_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="RESERVE_FLAG" DbType="String" />
                            <asp:Parameter Name="TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="COBRA_ADMIN_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IRS_5500_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IRS_5500_COMMISSION_FLAG" DbType="String" />
                            <asp:Parameter Name="ESCROW_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ADJUST_PENNY_FLAG" DbType="String" />
                            <asp:Parameter Name="EDH_ALLOWANCE_FLAG" DbType="String" />
                            <asp:Parameter Name="PPO_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="TECH_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="CARRIER_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IAC_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="AMC_ALLOWANCE_FLAG" DbType="String" />
                            <asp:Parameter Name="MGU_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="RESERVE_FLAG" DbType="String" />
                            <asp:Parameter Name="TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="COBRA_ADMIN_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IRS_5500_FEE_FLAG" DbType="String" />
                            <asp:Parameter Name="IRS_5500_COMMISSION_FLAG" DbType="String" />
                            <asp:Parameter Name="ESCROW_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
