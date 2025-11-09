<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GROUPACAINFO.aspx.vb" Inherits="Groups_GROUPACAINFO" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>

    <form id="fmACAReportingSetup" runat="server">
    <telerik:RadScriptManager ID="rsmACAReportingSetup" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpACAReportingSetup" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramACAReportingSetup" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblACAReportingSetup">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblACAReportingSetup" LoadingPanelID="ralpACAReportingSetup" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <table id="tblACAReportingSetup" width="100%" runat="server">
        <tr>
            <td>
                <table width="100%" runat="server" cellspacing="0">
                    <tr>
                        <td style="width: 20%">
                            <table width="100%" runat="server" cellspacing="0">
                                <tr>
                                    <td align="left" style="white-space: nowrap; width: 30%">
                                        <asp:Label runat="server" Width="100%" ID="lblGroup" Text="Group Num"></asp:Label>
                                    </td>
                                    <td style="width: 65%">
                                        <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server"></uc:ucGroupForGrid>
                                    </td>
                                    <td align="left" style="width: 2%">
                                        <asp:ImageButton ID="imgSearchGrpnum" runat="server" text="Enter Value Of Find" autopostback="true"
                                            ImageUrl="~/Picture/FindImage.jpg" Width="18px" OnClientClick="return imgSearchGrpnum_OnClientClicked(this)" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td align="left" colspan="2" style="width: 35%">
                            <table width="100%" runat="server" cellspacing="0">
                                <tr>
                                    <td align="left" style="width: 10%">
                                        <asp:Label runat="server" Width="100%" ID="lblname" Text="Name"></asp:Label>
                                    </td>
                                    <td align="left" colspan="2" style="width: 90%">
                                        <telerik:RadTextBox runat="server" ID="rtbGrpName" Enabled="false" MaxLength="100"
                                            Width="100%">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td align="left" colspan="2" style="width: 35%">
                            <table width="100%" runat="server" cellspacing="0">
                                <tr>
                                    <td align="left" colspan="2" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkGroupInfo" runat="server" OnClientClick="return lnkGroupInfo_OnClientClick(this);"
                                            Text="Add Additional Info"></asp:LinkButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td align="left" style="width: 30%">
                        </td>
                    </tr>
                </table>
                <table runat="server" cellspacing="1" style="table-layout: fixed; width: 100%">
                    <tr>
                        <td colspan="6" valign="top">
                            <asp:SqlDataSource ID="sdsPayrollStates" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT STATE_CODE
                                             ,PAYROLL_STATE_ID                                            
                                       FROM  
                                             payroll_states
                                       ORDER BY 
                                              STATE_CODE ASC"></asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6" valign="top">
                            <telerik:RadGrid ID="rgLocation" runat="server" CellSpacing="-1" DataSourceID="sdsLocation"
                                AllowSorting="true" PageSize="5" AllowPaging="true" Width="100%" GridLines="None"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valLocation" />
                                <ClientSettings EnablePostBackOnRowClick="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgLocation_OnCommand" OnGridCreated="rgLocation_OnGridCreated"
                                        OnBatchEditOpened="rgLocation_OnBatchEditOpened" OnRowSelecting="rgLocation_OnRowSelecting"
                                        OnRowClick="RadGrid_OnRowClick" OnBatchEditClosed="rgLocation_OnBatchEditClosed" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling FrozenColumnsCount="4" />
                                </ClientSettings>
                                <PagerStyle AlwaysVisible="false" Mode="NextPrevAndNumeric" />
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_REP_INFO_ID" DataSourceID="sdsLocation"
                                    ClientDataKeyNames="ACA_REP_INFO_ID" EditMode="Batch" AllowMultiColumnSorting="true"
                                    CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add FEINs" />
                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" OnClientClick="return AddNewRecordButtonLocation_OnClientClick(this);"
                                                        runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add FEIN" />
                                                </td>
                                                <td style="width: 50px; white-space: nowrap">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return AddNewRecordButtonLocation_OnClientClick(this);"
                                                        Text="Add FEIN"></asp:LinkButton>
                                                </td>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                        OnClientClick="return MulipleFEINSaveChanges_OnClientClick(this)" />
                                                </td>
                                                <td style="width: 75px; white-space: nowrap;">
                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return MulipleFEINSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                        OnClientClick="return MulitipleFEINCancelChanges_OnClientClick(this)" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return MulitipleFEINCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                            AllowFiltering="false" AllowSorting="false">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgbtnApply" runat="server" ToolTip="Apply" ImageUrl="~/Picture/apply.png"
                                                    Width="20px" Height="20px" />
                                            </ItemTemplate>
                                            <HeaderStyle Width="60px"></HeaderStyle>
                                            <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                            AllowFiltering="false" AllowSorting="false">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgbtnGenerate" runat="server" ToolTip="Regenerate" ImageUrl="~/Picture/Regenerate.jpg"
                                                    Width="20px" Height="20px" />
                                            </ItemTemplate>
                                            <HeaderStyle Width="60px"></HeaderStyle>
                                            <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="60%"
                                            DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbAccrMngr" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbActiveFlag" TabIndex="1" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbActiveFlag" runat="server" Checked="true" TabIndex="1" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbActiveFlag" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="80px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>

                                        <telerik:GridTemplateColumn DataField="EMPLOYER_NAME" FilterControlAltText="Filter EMPLOYER_NAME column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Employer Name"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="EMPLOYER_NAME"
                                            UniqueName="EMPLOYER_NAME">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbEmployerName" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("EMPLOYER_NAME") %>'
                                                    TabIndex="3" MaxLength="60" Width="160px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEmployerName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEmployerName" runat="server" ControlToValidate="rtbEmployerName"
                                                    ErrorMessage="Please enter Empolyer Name" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbEmployerName" SkinID="NoBold" runat="server" Text='<%# Eval("EMPLOYER_NAME") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="230px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="230px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EIN" FilterControlAltText="Filter EIN column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="FEIN"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="EIN" UniqueName="EIN">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbEIN" runat="server" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("EIN") %>' MaxLength="60"
                                                    TabIndex="4" Width="90px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvEIN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEIN" runat="server" ControlToValidate="rtbEIN"
                                                    ErrorMessage="Please enter FEIN" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbEIN" SkinID="NoBold" runat="server" Text='<%# Eval("EIN") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="130px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="130px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address 1"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="ADDRESS_1"
                                            UniqueName="ADDRESS_1">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbAddress1" runat="server" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="5" Text='<%# Bind("ADDRESS_1") %>'
                                                    Width="130px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                                    ErrorMessage="Please enter Address1" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbAddress1" SkinID="NoBold" runat="server" Text='<%# Eval("ADDRESS_1") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="180px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="180px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Address 2"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="ADDRESS_2"
                                            UniqueName="ADDRESS_2">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbAddress2" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="6" Text='<%# Bind("ADDRESS_2") %>'
                                                    Width="130px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbAddress2" SkinID="NoBold" runat="server" Text='<%# Eval("ADDRESS_2") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="170px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="170px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="City"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CITY" UniqueName="CITY">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbCity" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="7" Text='<%# Bind("CITY") %>'
                                                    Width="90px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvCity" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                    ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbCity" SkinID="NoBold" runat="server" Text='<%# Eval("CITY") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="130px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="130px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="STATE_CODE" FilterControlAltText="Filter STATE_CODE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="State"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="STATE_CODE"
                                            UniqueName="STATE_CODE">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbState" runat="server" DataTextField="STATE_CODE" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                    MarkFirstMatch="true" DataValueField="STATE_CODE" DataSourceID="sdsPayrollStates"
                                                    EmptyMessage="Select" Filter="StartsWith" MaxLength="2" TabIndex="8" DropDownWidth="80px"
                                                    Width="90%">
                                                    <Items>
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbState"
                                                    ErrorMessage="Please select State" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbState" SkinID="NoBold" runat="server" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Zip"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="ZIP" UniqueName="ZIP">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbZip" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10" TabIndex="9" Text='<%# Bind("ZIP") %>'
                                                    Width="100px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvZip" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                    ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbZip" SkinID="NoBold" runat="server" Text='<%# Eval("ZIP") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="140px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="140px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="Report Only 1094?" DataField ="REPORT_ONLY_1094_FLAG" FilterControlAltText="Filter REPORT_ONLY_1094_FLAG column"
                                            SortExpression="REPORT_ONLY_1094_FLAG" UniqueName="REPORT_ONLY_1094_FLAG" FilterControlWidth="60%"
                                            DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbReportOnlyFlag" Width="100%" MarkFirstMatch="true" runat="server" 
                                                     OnClientKeyPressing="OnClientKeyPressing"  Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("REPORT_ONLY_1094_FLAG").CurrentFilterValue %>'
                                                     OnClientSelectedIndexChanged="rcbReportOnlyFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem  Text="All" Value="All" Selected="true" />
                                                         <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbReportOnlyFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbReportOnlyFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("REPORT_ONLY_1094_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("REPORT_ONLY_1094_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID ="cbReportOny1094Flag"  TabIndex="10" runat="server" Checked='<%# IIf(Eval("REPORT_ONLY_1094_FLAG") = "Y", "TRUE", "FALSE") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbReportOny1094Flag" runat="server" Checked="true"  TabIndex="10" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbReportOny1094Flag" runat="server" Checked='<%# IIf(Eval("REPORT_ONLY_1094_FLAG") = "Y", "TRUE", "FALSE") %>'
                                                    Enabled="false" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="80px" Wrap="true" />
                                            <ItemStyle Wrap="false" HorizontalAlign="Center" Width="80px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>

                                        <telerik:GridTemplateColumn DataField="CON_FIRST_NAME_1094" FilterControlAltText="Filter CON_FIRST_NAME_1094 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person First Name 1094"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_FIRST_NAME_1094"
                                            UniqueName="CON_FIRST_NAME_1094">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonFirstName" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_FIRST_NAME_1094") %>'
                                                    TabIndex="11" MaxLength="40" Width="210px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactPersonFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactPersonFirstName" runat="server" ControlToValidate="rtbContactPersonFirstName"
                                                    ErrorMessage="Please enter Contact <br /> Person First Name 1094" ForeColor="Red"
                                                    ValidationGroup="valLocation" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonFirstName" SkinID="NoBold" runat="server" Text='<%# Eval("CON_FIRST_NAME_1094") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="260px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="260px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_MIDDLE_INITIAL_1094" FilterControlAltText="Filter CON_MIDDLE_INITIAL_1094 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person MI 1094"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_MIDDLE_INITIAL_1094"
                                            UniqueName="CON_MIDDLE_INITIAL_1094">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonMI" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_MIDDLE_INITIAL_1094") %>'
                                                    TabIndex="12" MaxLength="10" Width="180px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonMI" SkinID="NoBold" runat="server" Text='<%# Eval("CON_MIDDLE_INITIAL_1094") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="200px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="200px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_LAST_NAME_1094" FilterControlAltText="Filter CON_LAST_NAME_1094 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person Last Name 1094"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_LAST_NAME_1094"
                                            UniqueName="CON_LAST_NAME_1094">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonLastName" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_LAST_NAME_1094") %>'
                                                    TabIndex="13" MaxLength="40" Width="210px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactPersonLastName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactPersonLastName" runat="server" ControlToValidate="rtbContactPersonLastName"
                                                    ErrorMessage="Please enter Contact <br /> Person Last Name 1094" ForeColor="Red"
                                                    ValidationGroup="valLocation" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonLastName" SkinID="NoBold" runat="server" Text='<%# Eval("CON_LAST_NAME_1094") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="260px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="260px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_SUFFIX_1094" FilterControlAltText="Filter CON_SUFFIX_1094 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person Suffix 1094"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_SUFFIX_1094"
                                            UniqueName="CON_SUFFIX_1094">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonSuffix" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_SUFFIX_1094") %>'
                                                    TabIndex="14" MaxLength="4" Width="180px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonSuffix" SkinID="NoBold" runat="server" Text='<%# Eval("CON_SUFFIX_1094") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="200px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="200px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CONTACT_NUMBER" FilterControlAltText="Filter CONTACT_NUMBER column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Number 1094"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CONTACT_NUMBER"
                                            UniqueName="CONTACT_NUMBER">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactNumber" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="15" Text='<%# Bind("CONTACT_NUMBER") %>'
                                                    Width="130px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactNumber" runat="server" ControlToValidate="rtbContactNumber"
                                                    ErrorMessage="Please enter Contact Number" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactNumber" SkinID="NoBold" runat="server" Text='<%# Eval("CONTACT_NUMBER") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="180px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="180px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_FIRST_NAME_1095" FilterControlAltText="Filter CON_FIRST_NAME_1095 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person First Name 1095"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_FIRST_NAME_1095"
                                            UniqueName="CON_FIRST_NAME_1095">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonFirstName1095" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_FIRST_NAME_1095") %>'
                                                    TabIndex="16" MaxLength="40" Width="210px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactPersonFirstName1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactPersonFirstName1095" runat="server" ControlToValidate="rtbContactPersonFirstName1095"
                                                    ErrorMessage="Please enter Contact <br /> Person First Name 1095" ForeColor="Red"
                                                    ValidationGroup="valLocation" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonFirstName1095" SkinID="NoBold" runat="server" Text='<%# Eval("CON_FIRST_NAME_1095") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="260px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="260px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_MIDDLE_INITIAL_1095" FilterControlAltText="Filter CON_MIDDLE_INITIAL_1095 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person MI 1095"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_MIDDLE_INITIAL_1095"
                                            UniqueName="CON_MIDDLE_INITIAL_1095">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonMI1095" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_MIDDLE_INITIAL_1095") %>'
                                                    TabIndex="17" MaxLength="10" Width="180px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonMI1095" SkinID="NoBold" runat="server" Text='<%# Eval("CON_MIDDLE_INITIAL_1095") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="200px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="200px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_LAST_NAME_1095" FilterControlAltText="Filter CON_LAST_NAME_1095 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person Last Name 1095"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_LAST_NAME_1095"
                                            UniqueName="CON_LAST_NAME_1095">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonLastName1095" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_LAST_NAME_1095") %>'
                                                    TabIndex="18" MaxLength="40" Width="210px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactPersonLastName1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactPersonLastName1095" runat="server" ControlToValidate="rtbContactPersonLastName1095"
                                                    ErrorMessage="Please enter Contact <br /> Person Last Name 1095" ForeColor="Red"
                                                    ValidationGroup="valLocation" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonLastName1095" SkinID="NoBold" runat="server" Text='<%# Eval("CON_LAST_NAME_1095") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="260px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="260px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CON_SUFFIX_1095" FilterControlAltText="Filter CON_SUFFIX_1095 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Person Suffix 1095"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CON_SUFFIX_1095"
                                            UniqueName="CON_SUFFIX_1095">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactPersonSuffix1095" Style="text-transform: uppercase"
                                                    runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CON_SUFFIX_1095") %>'
                                                    TabIndex="19" MaxLength="4" Width="180px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactPersonSuffix1095" SkinID="NoBold" runat="server" Text='<%# Eval("CON_SUFFIX_1095") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="200px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="200px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CONTACT_NUMBER_1095" FilterControlAltText="Filter CONTACT_NUMBER_1095 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Number 1095"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="CONTACT_NUMBER_1095"
                                            UniqueName="CONTACT_NUMBER_1095">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbContactNumber1095" Style="text-transform: uppercase" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="20" Text='<%# Bind("CONTACT_NUMBER_1095") %>'
                                                    Width="160px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvContactNumber1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvContactNumber1095" runat="server" ControlToValidate="rtbContactNumber1095"
                                                    ErrorMessage="Please enter Contact Number 1095" ForeColor="Red" ValidationGroup="valLocation"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbContactNumber1095" SkinID="NoBold" runat="server" Text='<%# Eval("CONTACT_NUMBER_1095") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="210px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="210px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AUTHOR_TRANS_FLAG" FilterControlAltText="Filter AUTHOR_TRANS_FLAG column"
                                            HeaderText="Authoritative Transmittal for ALE Member?" SortExpression="AUTHOR_TRANS_FLAG"
                                            UniqueName="AUTHOR_TRANS_FLAG" FilterControlWidth="60%" DataType="System.String"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbAuthorTransFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AUTHOR_TRANS_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbAuthorTransFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbAuthorTransFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbAuthorTransFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("AUTHOR_TRANS_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("AUTHOR_TRANS_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAuthoritativeTransmittalforALEMem" runat="server" Checked='<%# IIF(Eval("AUTHOR_TRANS_FLAG")="Y","True","False") %>'
                                                    TabIndex="21" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAuthoritativeTransmittalforALEMem" TabIndex="21" runat="server" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAuthoritativeTransmittalforALEMem" runat="server" Checked='<%# IIF(Eval("AUTHOR_TRANS_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="300px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AGG_ALE_GROUP_FLAG" FilterControlAltText="Filter AGG_ALE_GROUP_FLAG column"
                                            HeaderText="Aggregated ALE Group?" SortExpression="AGG_ALE_GROUP_FLAG" UniqueName="AGG_ALE_GROUP_FLAG"
                                            FilterControlWidth="60%" DataType="System.String" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbAggAleGrpFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AGG_ALE_GROUP_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbAggAleGrpFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbAggAleGrpFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbAggAleGrpFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("AGG_ALE_GROUP_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("AGG_ALE_GROUP_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAggregatedALEGroup" TabIndex="22" runat="server" Checked='<%# IIF(Eval("AGG_ALE_GROUP_FLAG")="Y","True","False") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAggregatedALEGroup" TabIndex="22" runat="server" Checked="true" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAggregatedALEGroup" runat="server" Checked='<%# IIF(Eval("AGG_ALE_GROUP_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="QOM_FLAG" FilterControlAltText="Filter QOM_FLAG column"
                                            HeaderText="Qualifying Offer Method?" SortExpression="QOM_FLAG" UniqueName="QOM_FLAG"
                                            FilterControlWidth="60%" DataType="System.String" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbQomFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("QOM_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbQomFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbQomFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbQomFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("QOM_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("QOM_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethod" TabIndex="23" runat="server" Checked='<%# IIF(Eval("QOM_FLAG")="Y","True","False") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethod" TabIndex="23" runat="server" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethod" runat="server" Checked='<%# IIF(Eval("QOM_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="180px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="QOM_TRANS_RELIEF_FLAG" FilterControlAltText="Filter QOM_TRANS_RELIEF_FLAG column"
                                            HeaderText="Qualifying Offer Method Transition Relief?" SortExpression="QOM_TRANS_RELIEF_FLAG"
                                            UniqueName="QOM_TRANS_RELIEF_FLAG" FilterControlWidth="60%" DataType="System.String"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbQomTransReliefFlag" Width="100%" MarkFirstMatch="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" runat="server" Filter="StartsWith"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("QOM_TRANS_RELIEF_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbQomTransReliefFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbQomTransReliefFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbQomTransReliefFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("QOM_TRANS_RELIEF_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("QOM_TRANS_RELIEF_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethodTransRelief" runat="server" Checked='<%# IIF(Eval("QOM_TRANS_RELIEF_FLAG")="Y","True","False") %>'
                                                    TabIndex="24" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethodTransRelief" TabIndex="24" runat="server" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbQualifyOfferMethodTransRelief" runat="server" Checked='<%# IIF(Eval("QOM_TRANS_RELIEF_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="270px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="270px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="SEC_4980H_TRANS_RELIEF_FLAG" FilterControlAltText="Filter SEC_4980H_TRANS_RELIEF_FLAG column"
                                            HeaderText="Section 4980H Transition Relief?" SortExpression="SEC_4980H_TRANS_RELIEF_FLAG"
                                            UniqueName="SEC_4980H_TRANS_RELIEF_FLAG" FilterControlWidth="60%" DataType="System.String"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbSec4980hFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SEC_4980H_TRANS_RELIEF_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbSec4980hFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbSec4980hFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbSec4980hFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("SEC_4980H_TRANS_RELIEF_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("SEC_4980H_TRANS_RELIEF_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbSec4980HTransRelief" TabIndex="25" runat="server" Checked='<%# IIF(Eval("SEC_4980H_TRANS_RELIEF_FLAG")="Y","True","False") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbSec4980HTransRelief" TabIndex="25" runat="server" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbSec4980HTransRelief" runat="server" Checked='<%# IIF(Eval("SEC_4980H_TRANS_RELIEF_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="200px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PER_OFFER_METH_FLAG" FilterControlAltText="Filter PER_OFFER_METH_FLAG column"
                                            HeaderText="98% Offer Method?" SortExpression="PER_OFFER_METH_FLAG" UniqueName="PER_OFFER_METH_FLAG"
                                            FilterControlWidth="60%" DataType="System.String" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbPerOfferMethFlag" Width="100%" MarkFirstMatch="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" runat="server" Filter="StartsWith"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PER_OFFER_METH_FLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbPerOfferMethFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbPerOfferMethFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbPerOfferMethFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("PER_OFFER_METH_FLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("PER_OFFER_METH_FLAG", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cb98OfferMethod" TabIndex="26" runat="server" Checked='<%# IIF(Eval("PER_OFFER_METH_FLAG")="Y","True","False") %>' />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cb98OfferMethod" TabIndex="26" runat="server" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cb98OfferMethod" runat="server" Checked='<%# IIF(Eval("PER_OFFER_METH_FLAG")="Y","TRUE","FALSE") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="False" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="120px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>                        
                                         <telerik:GridTemplateColumn DataField="ORIGIN_HEALTH_CVG" FilterControlAltText="Filter ORIGIN_HEALTH_CVG column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Origin Health Cvg"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="ORIGIN_HEALTH_CVG" 
                                            UniqueName="ORIGIN_HEALTH_CVG">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbOriginHealthCvg" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                    MarkFirstMatch="true"    
                                                    Filter="StartsWith" MaxLength="2" TabIndex="27" DropDownWidth="60px"
                                                    Width="70%">                                                   
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="B" Value="B" runat="server" Selected="true"/>
                                                        <telerik:RadComboBoxItem Text="G" Value="G" runat="server" />
                                                    </Items>
                                                </telerik:RadComboBox>                                               
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblOriginHealthCvg" SkinID="NoBold" runat="server" Text='<%# Eval("ORIGIN_HEALTH_CVG") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                            UniqueName="DeleteCommandColumn" ConfirmTextFields="EMPLOYER_NAME">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsLocation" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              arc.aca_rep_info_id
	                                            , arc.active_flag
	                                            , arc.employer_name
	                                            , arc.ein
	                                            , arc.address_1
	                                            , arc.address_2
	                                            , arc.city
	                                            , arc.state_code
	                                            , arc.zip
	                                            , arc.con_first_name_1094
	                                            , arc.con_middle_initial_1094
	                                            , arc.con_last_name_1094
	                                            , arc.con_suffix_1094
	                                            , arc.contact_number
	                                            , arc.con_first_name_1095
	                                            , arc.con_middle_initial_1095
	                                            , arc.con_last_name_1095
	                                            , arc.con_suffix_1095
	                                            , arc.contact_number_1095
	                                            , arc.author_trans_flag
	                                            , arc.agg_ale_group_flag
	                                            , arc.qom_flag
                                                , arc.qom_trans_relief_flag
	                                            , arc.sec_4980h_trans_relief_flag
	                                            , arc.per_offer_meth_flag
                                                , arc.report_only_1094_flag
                                                , arc.origin_health_cvg
                                            FROM
	                                            aca_reporting_info arc
	                                            JOIN  groups g ON (arc.grp_id = g.grp_id)
                                            WHERE
	                                            g.grp_id=:P_GRP_ID
                             ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="hfSelGrpID" Name="P_GRP_ID" PropertyName="Value"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgFTEEquivalents" runat="server" DataSourceID="sdsFTEEquivalents"
                                AllowSorting="true" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <ValidationSettings ValidationGroup="valFTEEquivalents" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgFTEEquivalents_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_FTE_EQU_ID" DataSourceID="sdsFTEEquivalents"
                                    EditMode="InPlace" AllowMultiColumnSorting="True" CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add ACA FTE Equivalent" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add ACA FTE Equivalent" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForFTE_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForFTE_OnClientClick(this);"
                                                        Text="Add ACA FTE Equivalent"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="FTE_EQUIVALENT_TYPE" FilterControlAltText="Filter FTE_EQUIVALENT_TYPE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="FTE Equivalent Type"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="FTE_EQUIVALENT_TYPE"
                                            UniqueName="FTE_EQUIVALENT_TYPE">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbFTEType" MaxLength="10" runat="server" Width="150px"
                                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" HighlightTemplatedItems="true"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FTE_EQUIVALENT_TYPE").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" OnClientSelectedIndexChanged="rcbFTEType_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SMALL" Value="SMALL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="LARGE" Value="LARGE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbFTEType" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbFTEType_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("FTE_EQUIVALENT_TYPE", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("FTE_EQUIVALENT_TYPE", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbFTEType" runat="server" TabIndex="1"
                                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="100px" AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="SMALL" Value="SMALL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="LARGE" Value="LARGE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lbFTEType" SkinID="NoBold" runat="server" TabIndex="1" Text='<%# Bind("FTE_EQUIVALENT_TYPE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lbFTEType" SkinID="NoBold" runat="server" Text='<%# Eval("FTE_EQUIVALENT_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    Style="padding-left: auto" ErrorMessage="Please enter Eff Date" ForeColor="Red"
                                                    ValidationGroup="valFTEEquivalents" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valFTEEquivalents"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this FTE Equivalent Type-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="FTE_EQUIVALENT_TYPE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsFTEEquivalents" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              afe.aca_fte_equ_id
	                                            , afe.effective_date
	                                            , afe.termination_date
	                                            , afe.fte_equivalent_type
                                            FROM
	                                             aca_fte_equivalents afe
                                            WHERE
	                                            afe.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            afe.effective_date DESC
                             ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" PropertyName="SelectedValue"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgACACoverage" runat="server" DataSourceID="sdsACACovearge"
                                AllowFilteringByColumn="false" GroupPanelPosition="Top" AllowSorting="True" Width="100%">
                                <ValidationSettings ValidationGroup="vgACACoverage" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="300px" />
                                    <ClientEvents OnGridCreated="GroupACA_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_REP_OFF_CVG_ID" CommandItemDisplay="top"
                                    EditMode="InPlace" AllowMultiColumnSorting="true">
                                    <CommandItemSettings RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblCmdItmTmplate" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add ACA Offer of Coverage" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForACACoverage_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Offered Coverages" CommandName="InitInsert"
                                                        ToolTip="Add ACA Offer of Coverage" SkinID="NoBold" OnClientClick="return AddNewRecordButtonForACACoverage_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            CancelText="Cancel" UniqueName="EditCommandColumn" HeaderStyle-Width="50px">
                                            <HeaderStyle Width="50px"></HeaderStyle>
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="ACA_CVG_TYP_CODE" FilterControlAltText="Filter ACA_CVG_TYP_CODE column"
                                            HeaderText="ACA Coverage Code" SortExpression="ACA_CVG_TYP_CODE" UniqueName="ACA_CVG_TYP_CODE"
                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                            <ItemTemplate>
                                                <asp:Label ID="lblFrmTypCode" runat="server" Text='<%# Eval("ACA_CVG_TYP_CODE") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbACACoverageCode" runat="server" Width="130px" SelectedValue='<%# Bind("ACA_CVG_TYP_CODE") %>'
                                                    DataTextField="ACA_CVG_TYP_CODE" DataValueField="ACA_CVG_TYP_CODE" DropDownWidth="500px"
                                                    EmptyMessage="Select" TabIndex="1" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                                    Filter="StartsWith" DataSourceID="sdsAcaCoverages" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 150px;" align="left" valign="top">
                                                                    <asp:Label ID="lblHeaderACACovCode" runat="server" Width="100px" Text="Coverage Code"></asp:Label>
                                                                </td>
                                                                <td style="width: 250px;" align="left" valign="top">
                                                                    <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 150px;" valign="top">
                                                                    <asp:Label ID="lblItemACACovCode" runat="server" SkinID="NoBold" Text='<%#Eval("aca_cvg_typ_code")%>'></asp:Label>
                                                                </td>
                                                                <td style="width: 250px;" valign="top">
                                                                    <asp:Label ID="lblItemACACovDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblManOrgUsers" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvACACoverageCode" runat="server" ControlToValidate="rcbACACoverageCode"
                                                    InitialValue="" ErrorMessage="Please select <br> ACA Coverage Code" ForeColor="Red"
                                                    ValidationGroup="vgACACoverage" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblAcaCvgTypeCode" SkinID="NoBold" runat="server" Text='<%# Eval("ACA_CVG_TYP_CODE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE" HeaderStyle-Width="150px" AutoPostBackOnFilter="true">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                    Width="100px" AutoPostBack="false" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                    ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red" ValidationGroup="vgACACoverage"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" HeaderStyle-Width="150px"
                                            AutoPostBackOnFilter="true">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                                    Width="100px" AutoPostBack="false" MaxDate="01-01-3000" MinDate="01-01-1800">
                                                    <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvOfferedTermDate" runat="server" ControlToValidate="rdpTermDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgACACoverage"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpEffDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold">
                                                </asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="ACA_CVG_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete this ACA Coverage Code - {0}?">
                                            <HeaderStyle Width="50px" Wrap="True" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsACACovearge" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              aroc.aca_rep_off_cvg_id
	                                            , aroc.effective_date
	                                            , aroc.termination_date
	                                            , aroc.aca_cvg_typ_code
                                            FROM
	                                             aca_rep_off_coverages aroc
                                            WHERE
	                                            aroc.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            aroc.effective_date DESC
                             ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" PropertyName="SelectedValue"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                            <asp:SqlDataSource ID="sdsAcaCoverages" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
	                                        aca_cvg_typ_code
                                            ,description
                                       FROM 
	                                        aca_coverages  
                                       WHERE
	                                        display_flag='Y'
                                       ORDER BY            
	                                        aca_cvg_typ_code"></asp:SqlDataSource>
                            <asp:SqlDataSource ID="sdsACASafeHarbors" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
	                                         safe_harbor_code
                                            , description
                                     FROM 
	                                        aca_safe_harbor_codes  
                                     WHERE
	                                        display_flag='Y'
                                     ORDER BY            
	                                        safe_harbor_code"></asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgLowestPremium" runat="server" DataSourceID="sdsLowestPremium" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="5"
                                AllowSorting="true" AllowFilteringByColumn="false" Width="100%" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic" Style="margin-left: 0px">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valLowestPremium" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgLowestPremium_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_LOW_PRE_ID,PREMIUM_TYPE"
                                    DataSourceID="sdsLowestPremium" EditMode="InPlace" AllowMultiColumnSorting="True"
                                    CommandItemDisplay="Top" ClientDataKeyNames="PREMIUM_TYPE">
                                    <CommandItemSettings AddNewRecordText="Add ACA Lowest Premium" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        OnClientClick="return AddNewRecordButtonForLowPrm_OnClientClick(this);" ToolTip="Add ACA Lowest Premium"
                                                        CommandName="InitInsert" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" OnClientClick="return AddNewRecordButtonForLowPrm_OnClientClick(this);"
                                                        runat="server" CommandName="InitInsert" Text="Add ACA Lowest Premium"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap;" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="PREMIUM_TYPE" FilterControlAltText="Filter PREMIUM_TYPE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Type"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="PREMIUM_TYPE"
                                            UniqueName="PREMIUM_TYPE">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbPremiumType" MaxLength="10" runat="server" Width="77px"
                                                    OnClientKeyPressing="rcbPremiumType_OnClientKeyPressing" Filter="StartsWith"
                                                    MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PREMIUM_TYPE").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbPremiumType_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                        <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                                        <telerik:RadComboBoxItem runat="server" Text="COBRA" Value="COBRA" />
                                                        <telerik:RadComboBoxItem runat="server" Text="RETIREE" Value="RETIREE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbPremiumType" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbPremiumType_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("PREMIUM_TYPE", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("PREMIUM_TYPE", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbPremiumType" TabIndex="0" runat="server"
                                                    OnClientKeyPressing="rcbPremiumType_OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="77px" AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbPremiumType_OnClientDropDownClosed">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                                        <telerik:RadComboBoxItem runat="server" Text="COBRA" Value="COBRA" />
                                                        <telerik:RadComboBoxItem runat="server" Text="RETIREE" Value="RETIREE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblPremiumType" SkinID="NoBold" runat="server" Text='<%# Bind("PREMIUM_TYPE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblPremiumType" SkinID="NoBold" runat="server" Text='<%# Bind("PREMIUM_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="87px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="87px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="LOWEST_PREMIUM" FilterControlAltText="Filter LOWEST_PREMIUM column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Lowest Premium"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="LOWEST_PREMIUM"
                                            UniqueName="LOWEST_PREMIUM">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbLowestPremium" runat="server" TabIndex="1" Width="70px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                    NumberFormat-DecimalDigits="4" Text='<%# Bind("LOWEST_PREMIUM") %>'>
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvLowestPremium" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvLowestPremium" runat="server" ControlToValidate="rntbLowestPremium"
                                                    ErrorMessage="Please enter<br />Lowest Premium" ForeColor="Red" ValidationGroup="valLowestPremium"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblLowestPremium" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n4}",Eval("LOWEST_PREMIUM")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" Width="92px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="92px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MAX_LIMIT" FilterControlAltText="Filter MAX_LIMIT column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Max Limit"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="MAX_LIMIT"
                                            UniqueName="MAX_LIMIT">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbMaxLimit" runat="server" TabIndex="2" Width="70px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                    NumberFormat-DecimalDigits="4" Text='<%# BIND("MAX_LIMIT") %>'>
                                                </telerik:RadNumericTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMaxLimit" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n4}",Eval("MAX_LIMIT")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" Width="92px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="92px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    ErrorMessage="Please enter <br /> Eff Date" ForeColor="Red" ValidationGroup="valLowestPremium"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="109px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="109px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="4" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valLowestPremium"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="109px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="109px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Type-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="PREMIUM_TYPE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsLowestPremium" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              alp.aca_low_pre_id
	                                            , alp.effective_date
	                                            , alp.termination_date
	                                            , alp.lowest_premium
                                                , alp.premium_type
                                                , alp.max_limit
                                            FROM
	                                             aca_lowest_premium alp
                                            WHERE                                                  
	                                            alp.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            alp.termination_date DESC, alp.effective_date DESC
                            ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" DbType="Int32"
                                        DefaultValue="0" PropertyName="SelectedValue" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgWaitingPeriod" runat="server" DataSourceID="sdsWaitingPeriod"
                                AllowSorting="true" AllowFilteringByColumn="false" Width="100%" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valWaitingPeriod" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgWaitingPeriod_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_WAIT_PER_ID" DataSourceID="sdsWaitingPeriod"
                                    EditMode="InPlace" AllowMultiColumnSorting="True" CommandItemDisplay="Top">
                                    <CommandItemSettings RefreshText="" AddNewRecordText="Add ACA Waiting Period" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        OnClientClick="return AddNewRecordButtonForWaitPrd_OnClientClick(this);" ToolTip="Add ACA Waiting Period"
                                                        CommandName="InitInsert" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return AddNewRecordButtonForWaitPrd_OnClientClick(this);"
                                                        CommandName="InitInsert" Text="Add ACA Waiting Period"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="WAITING_DURATION" FilterControlAltText="Filter WAITING_DURATION column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Duration"
                                            DataType="System.String" FilterControlWidth="40%" SortExpression="WAITING_DURATION"
                                            UniqueName="WAITING_DURATION">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbWaitingDuraion" MaxLength="10" runat="server" Width="80px"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("WAITING_DURATION").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbWaitingDuraion_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                        <telerik:RadComboBoxItem runat="server" Text="DAYS" Value="DAYS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WEEKS" Value="WEEKS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MONTHS" Value="MONTHS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="YEARS" Value="YEARS" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbWaitingDuraion" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbWaitingDuraion_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("WAITING_DURATION", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("WAITING_DURATION", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbWaitingDuraion" runat="server" AppendDataBoundItems="true"
                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" SelectedValue='<%# Eval("WAITING_DURATION") %>'
                                                    OnClientKeyPressing="OnClientKeyPressing" Width="80px">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="DAYS" Value="DAYS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WEEKS" Value="WEEKS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MONTHS" Value="MONTHS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="YEARS" Value="YEARS" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblWaitingDuration" SkinID="NoBold" runat="server" Text='<%# Eval("WAITING_DURATION") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="95px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="950px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="WAITING_PERIOD" FilterControlAltText="Filter WAITING_PERIOD column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Period"
                                            DataType="System.Int32" FilterControlWidth="55%" SortExpression="WAITING_PERIOD"
                                            UniqueName="WAITING_PERIOD">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rtbWaitingPeriod" runat="server" MaxLength="10" Width="50px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                    TabIndex="3" Text='<%# Bind("WAITING_PERIOD") %>'>
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvWaitingPeriod" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvWaitingPeriod" runat="server" ControlToValidate="rtbWaitingPeriod"
                                                    ErrorMessage="Please enter <br>Period" ForeColor="Red" ValidationGroup="valWaitingPeriod"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbWaitingPeriod" SkinID="NoBold" runat="server" Text='<%# Eval("WAITING_PERIOD") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="80px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="80px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RULE_ON_PERIOD" FilterControlAltText="Filter RULE_ON_PERIOD column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Rule On Period"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="RULE_ON_PERIOD"
                                            UniqueName="RULE_ON_PERIOD">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbRuleOnPeriod" MaxLength="10" runat="server" Width="130px"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                    DropDownWidth="150px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RULE_ON_PERIOD").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbRuleOnPeriod_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FIRST_OF_FOLLOW_MON" Value="FIRST_OF_FOLLOW_MON" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EVENT_DATE" Value="EVENT_DATE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbRuleOnPeriod" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbRuleOnPeriod_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("RULE_ON_PERIOD", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("RULE_ON_PERIOD", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbRuleOnPeriod" runat="server" Width="135px"
                                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DropDownWidth="150px" AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" TabIndex="4" SelectedValue='<%# Bind("RULE_ON_PERIOD") %>'>
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="FIRST_OF_FOLLOW_MON" Value="FIRST_OF_FOLLOW_MON" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EVENT_DATE" Value="EVENT_DATE" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblRuleOnPeriod" SkinID="NoBold" runat="server" Text='<%# Eval("RULE_ON_PERIOD") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="145px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="145px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="5" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="valWaitingPeriod"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="70%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="6" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valWaitingPeriod"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Duration-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="WAITING_DURATION">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsWaitingPeriod" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              awp.aca_wait_per_id
	                                            , awp.effective_date
	                                            , awp.termination_date
	                                            , awp.rule_on_period
                                                , awp.waiting_period
                                                , awp.waiting_duration
                                            FROM
	                                             aca_waiting_periods awp
                                            WHERE
	                                            awp.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            awp.effective_date DESC
                            ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" DbType="Int32"
                                        DefaultValue="0" PropertyName="SelectedValue" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgSafeHarbor" runat="server" DataSourceID="sdsSafeHarbor" Width="100%"
                                AllowSorting="true" AutoGenerateColumns="False" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valSafeHarbor" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgSafeHarbor_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView DataKeyNames="ACA_REP_SAFE_HAR_ID" DataSourceID="sdsSafeHarbor"
                                    EditMode="InPlace" AllowMultiColumnSorting="True" CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add ACA Safe Harbor" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add ACA Safe Harbor" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForSafeHarbor_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForSafeHarbor_OnClientClick(this);"
                                                        Text="Add ACA Safe Harbor"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="SAFE_HARBOR_CODE" FilterControlAltText="Filter SAFE_HARBOR_CODE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Safe Harbor Code"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="SAFE_HARBOR_CODE"
                                            UniqueName="SAFE_HARBOR_CODE">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbSafeHarborCode" runat="server" TabIndex="1"
                                                    DataSourceID="sdsACASafeHarbors" DataValueField="safe_harbor_code" DataTextField="safe_harbor_code"
                                                    SelectedValue='<%# Bind("SAFE_HARBOR_CODE") %>' OnClientKeyPressing="OnClientKeyPressing"
                                                    DropDownWidth="500px" ClientEvents-OnKeyPress="RestrictEnterKey" Width="130px"
                                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="Select"
                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 150px;" align="left" valign="top">
                                                                    <asp:Label ID="lblHeaderSafeCode" runat="server" Width="100px" Text="Safe Harbor Code"></asp:Label>
                                                                </td>
                                                                <td style="width: 250px;" align="left" valign="top">
                                                                    <asp:Label ID="lblHeaderSafeDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 150px;" valign="top">
                                                                    <asp:Label ID="lblItemSafeCode" runat="server" SkinID="NoBold" Text='<%#Eval("safe_harbor_code")%>'></asp:Label>
                                                                </td>
                                                                <td style="width: 250px;" valign="top">
                                                                    <asp:Label ID="lblItemSafeDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblreqSafeHarborCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvSafeHarborCode" runat="server" ControlToValidate="rcbSafeHarborCode"
                                                    ErrorMessage="Please select Safe Harbor Code" ForeColor="Red" ValidationGroup="valSafeHarbor"
                                                    Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblSafeHarborCode" SkinID="NoBold" runat="server" Text='<%# Eval("SAFE_HARBOR_CODE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblSafeHarborCode" SkinID="NoBold" runat="server" Text='<%# Eval("SAFE_HARBOR_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="130px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="130px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="valSafeHarbor"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valSafeHarbor"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Safe Harbor Code-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="SAFE_HARBOR_CODE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsSafeHarbor" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              arsh.aca_rep_safe_har_id
	                                            , arsh.effective_date
	                                            , arsh.termination_date
	                                            , arsh.safe_harbor_code
                                            FROM
	                                             aca_rep_safe_harbor arsh
                                            WHERE
	                                            arsh.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            arsh.effective_date DESC
                            ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" DbType="Int32"
                                        DefaultValue="0" PropertyName="SelectedValue" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgACARepFundType" runat="server" DataSourceID="sdsRepFundType"
                                AllowSorting="true" Width="100%" AutoGenerateColumns="False" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valRepFundType" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgACARepFundType_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView DataSourceID="sdsRepFundType" EditMode="InPlace" AllowMultiColumnSorting="True"
                                    DataKeyNames="ACA_REP_FUND_TYP_ID" CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add Fund Type" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Fund Type" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForFundType_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForFundType_OnClientClick(this);"
                                                        Text="Add Fund Type"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="ACA_FUND_TYP_CODE" FilterControlAltText="Filter ACA_FUND_TYP_CODE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Fund Type Code"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="ACA_FUND_TYP_CODE"
                                            UniqueName="ACA_FUND_TYP_CODE">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbFundTypeCode" MaxLength="10" runat="server" Width="120px"
                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACA_FUND_TYP_CODE").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbFundTypeCode_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FULL-INS" Value="FULL-INS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SELF-INS" Value="SELF-INS" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbSafeHarborCode" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbFundTypeCode_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("ACA_FUND_TYP_CODE", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("ACA_FUND_TYP_CODE", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbFundTypeCode" runat="server" TabIndex="1"
                                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="120px" AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="0" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FULL-INS" Value="FULL-INS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SELF-INS" Value="SELF-INS" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblreqFundTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvFundTypeCode" runat="server" ControlToValidate="rcbFundTypeCode"
                                                    ErrorMessage="Please select Fund Type Code" ForeColor="Red" ValidationGroup="valRepFundType"
                                                    InitialValue="Select" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblFundTypeCode" SkinID="NoBold" runat="server" Text='<%# Eval("ACA_FUND_TYP_CODE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblFundTypeCode" SkinID="NoBold" runat="server" Text='<%# Eval("ACA_FUND_TYP_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="130px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="130px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpFundTypeEffectiveDate" runat="server" Width="100px"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpFundTypeEffectiveDate"
                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="valRepFundType"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpFundTypeTerminationDate" runat="server" Width="100px"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTRefFundTypeTermDate" runat="server" ControlToValidate="rdpFundTypeTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valRepFundType"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpFundTypeEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Fund Type Code-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="ACA_FUND_TYP_CODE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsRepFundType" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              arft.aca_rep_fund_typ_id
	                                            , arft.effective_date
	                                            , arft.termination_date
	                                            , arft.aca_fund_typ_code
                                            FROM
	                                             aca_rep_fund_types arft
                                            WHERE
	                                            arft.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            arft.effective_date DESC
                            ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" DbType="Int32"
                                        DefaultValue="0" PropertyName="SelectedValue" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" valign="top">
                            <telerik:RadGrid ID="rgPlanStartMonth" runat="server" Width="100%" AutoGenerateColumns="False"
                                AllowSorting="true" DataSourceID="sdsPlanStartMonth" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic">
                                <GroupingSettings CaseSensitive="false" />
                                <ValidationSettings ValidationGroup="valPlanStartMonth" />
                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    <ClientEvents OnCommand="rgPlanStartMonth_OnCommand" OnGridCreated="GroupACA_OnGridCreated"
                                        OnRowSelecting="RadGrid_OnRowSelecting" OnRowClick="RadGrid_OnRowClick" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                </ClientSettings>
                                <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="True" CommandItemDisplay="Top"
                                    DataKeyNames="ACA_PLN_START_MON_ID" DataSourceID="sdsPlanStartMonth">
                                    <CommandItemSettings AddNewRecordText="Add Plan Start Month" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Plan Start Month" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForPlanMonth_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonForPlanMonth_OnClientClick(this);"
                                                        Text="Add Plan Start Month"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="MONTH" FilterControlAltText="Filter MONTH column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Month"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="MONTH" UniqueName="MONTH">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbMonth" MaxLength="10" runat="server" Width="120px" OnClientKeyPressing="OnClientKeyPressing"
                                                    Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("MONTH").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbMonth_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="01" Value="01" />
                                                        <telerik:RadComboBoxItem runat="server" Text="02" Value="02" />
                                                        <telerik:RadComboBoxItem runat="server" Text="03" Value="03" />
                                                        <telerik:RadComboBoxItem runat="server" Text="04" Value="04" />
                                                        <telerik:RadComboBoxItem runat="server" Text="05" Value="05" />
                                                        <telerik:RadComboBoxItem runat="server" Text="06" Value="06" />
                                                        <telerik:RadComboBoxItem runat="server" Text="07" Value="07" />
                                                        <telerik:RadComboBoxItem runat="server" Text="08" Value="08" />
                                                        <telerik:RadComboBoxItem runat="server" Text="09" Value="09" />
                                                        <telerik:RadComboBoxItem runat="server" Text="10" Value="10" />
                                                        <telerik:RadComboBoxItem runat="server" Text="11" Value="11" />
                                                        <telerik:RadComboBoxItem runat="server" Text="12" Value="12" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbSafeHarborCode" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbMonth_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("MONTH", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("MONTH", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox Filter="StartsWith" ID="rcbMonth" runat="server" TabIndex="1"
                                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="120px" AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanging="rcbMonth_OnClientSelectedIndexChanging"
                                                    OnClientDropDownClosing="rcbMonth_OnClientDropDownClosing" OnClientDropDownOpening="rcbMonth_OnClientDropDownOpening">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="Select" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="00" Value="00" />
                                                        <telerik:RadComboBoxItem runat="server" Text="01" Value="01" />
                                                        <telerik:RadComboBoxItem runat="server" Text="02" Value="02" />
                                                        <telerik:RadComboBoxItem runat="server" Text="03" Value="03" />
                                                        <telerik:RadComboBoxItem runat="server" Text="04" Value="04" />
                                                        <telerik:RadComboBoxItem runat="server" Text="05" Value="05" />
                                                        <telerik:RadComboBoxItem runat="server" Text="06" Value="06" />
                                                        <telerik:RadComboBoxItem runat="server" Text="07" Value="07" />
                                                        <telerik:RadComboBoxItem runat="server" Text="08" Value="08" />
                                                        <telerik:RadComboBoxItem runat="server" Text="09" Value="09" />
                                                        <telerik:RadComboBoxItem runat="server" Text="10" Value="10" />
                                                        <telerik:RadComboBoxItem runat="server" Text="11" Value="11" />
                                                        <telerik:RadComboBoxItem runat="server" Text="12" Value="12" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblreqMonth" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvMonth" runat="server" ControlToValidate="rcbMonth"
                                                    ErrorMessage="Please select Month" ForeColor="Red" ValidationGroup="valPlanStartMonth"
                                                    InitialValue="Select" Display="Dynamic">
                                                </asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblMonth" SkinID="NoBold" runat="server" Text='<%# Eval("MONTH") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMonth" SkinID="NoBold" runat="server" Text='<%# Eval("MONTH") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="130px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="130px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Eff Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpPlanEffectiveDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                    <DateInput ID="diEffDate" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblrfvEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpPlanEffectiveDate"
                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="valPlanStartMonth"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Term Date"
                                            DataType="System.DateTime" FilterControlWidth="80%" SortExpression="TERMINATION_DATE"
                                            UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpPlanTerminationDate" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                    <DateInput ID="diTermDate" TabIndex="3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvPlanTermDate" runat="server" ControlToValidate="rdpPlanTerminationDate"
                                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valPlanStartMonth"
                                                    ForeColor="Red" Type="Date" ControlToCompare="rdpPlanEffectiveDate" ErrorMessage="To Date should be <br>greater than Eff Date"></asp:CompareValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Plan Start Month-{0}?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="MONTH">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="25px" Wrap="False" VerticalAlign="Top" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsPlanStartMonth" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                              apsm.aca_pln_start_mon_id
	                                            , apsm.effective_date
	                                            , apsm.termination_date
	                                            , apsm.month
                                            FROM
	                                             aca_plan_start_month apsm
                                            WHERE
	                                            apsm.aca_rep_info_id=:P_ACA_REP_INFO_ID
                                            ORDER BY
	                                            apsm.effective_date DESC
                            ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgLocation" Name="P_ACA_REP_INFO_ID" DbType="Int32"
                                        DefaultValue="0" PropertyName="SelectedValue" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td valign="top">
                <asp:HiddenField ID="hfSelGrpID" runat="server" />
                <asp:HiddenField ID="hfSaveChanges" runat="server" />
                <asp:HiddenField ID="hfGrpName" runat="server" />
                <asp:HiddenField ID="hfAcaRepInfoID" runat="server" />
                <uc:ucSearchGroup ID="ucSearchGroup" runat="server"></uc:ucSearchGroup>
            </td>
            <td>
                <telerik:RadWindow ID="rwACAGroupInfo" runat="server" Behaviors="Close, Move, Resize"
                    Height="450px" Style="display: none" DestroyOnClose="true" VisibleStatusbar="false"
                    Title="Additional Info" Modal="true" Width="730px" OnClientBeforeClose="rwACAGroupInfo_OnClientBeforeClose" OnClientClose="rwACAGroupInfo_OnClientClose">
                    <ContentTemplate>
                        <table id="tblGroupInfo" runat="server" width="670px">
                            <tr>
                                <td align="left" style="white-space: nowrap">
                                    <asp:CheckBox ID="cbAllowTransformFlag" runat="server" Text="Allow Transform?" Checked="true" />
                                </td>
                            </tr>
                            <tr>
                                <td width="60px">
                                    <asp:Label ID="lblEmailID" runat="server" Text="Email ID(s)"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" width="210px">
                                    <telerik:RadTextBox ID="rtbEmailID" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2" TextMode="MultiLine" Width="100%">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblNotes" runat="server" Text="Notes"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadEditor ID="reConcerns" runat="server" Width="100%" NewLineMode="Br" Height="250px"
                                        TabIndex="3" ContentAreaMode="Div" SkinID="SettingProperties" EnableResize="false" 
                                        StripFormattingOnPaste="All" Style="font-family: Segoe UI; font-size: 12pt;" 
                                        EditModes="Design">
                                        <Tools>
                                            <telerik:EditorToolGroup>
                                                <telerik:EditorTool Name="Undo" />
                                                <telerik:EditorTool Name="Redo" />
                                                <telerik:EditorTool Name="Cut" />
                                                <telerik:EditorTool Name="Copy" />
                                                <telerik:EditorTool Name="Paste" />
                                                <telerik:EditorSeparator Visible="true" />
                                                <telerik:EditorTool Name="Bold" />
                                                <telerik:EditorTool Name="Italic" />
                                                <telerik:EditorTool Name="Underline" />
                                                <telerik:EditorTool Name="ForeColor" />
                                                <telerik:EditorSeparator Visible="true" />
                                                <telerik:EditorTool Name="InsertUnorderedList" />
                                                <telerik:EditorTool Name="InsertOrderedList" />
                                            </telerik:EditorToolGroup>
                                        </Tools>
                                    </telerik:RadEditor>
                                </td>
                            </tr>
                            <tr>
                                <td align="center" valign="top" colspan="4">
                                    <telerik:RadButton ID="rbtnSave" runat="server" Text="Save" AutoPostBack="false"
                                        TabIndex="4" CausesValidation="true" OnClientClicked="rbtnSave_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbtnCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                        TabIndex="5" OnClientClicked="rbtnCancel_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadButton ID="btnSelLocation" runat="server" Style="display: none">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <telerik:RadScriptBlock ID="rsbACAReportingSetup" runat="server">
        <script type="text/javascript">
            var active = 0;
            var keyPress = '';
            var alertFlag = 'YES';

            // Right click open row in rgLocaation-hide browser window
            document.oncontextmenu = function () {
                return false;
            }

            function rgLocation_OnCommand(sender, args) {
                var rgLocation = $find('<%= rgLocation.ClientID %>').get_masterTableView();
                if (document.getElementById("<%= hfSelGrpID.ClientID %>").value == 0) {
                    alert("Please select Group Num before enter Location");
                    args.set_cancel(true);
                }
            }

            function rgLocation_OnBatchEditOpened(sender, args) {                
                 if (args.get_columnUniqueName() == "ORIGIN_HEALTH_CVG") {
                                var rcbOriginHealthCvg = $telerik.findControl(args.get_cell(), "rcbOriginHealthCvg");
                                if (rcbOriginHealthCvg.get_value() == "") {
                                    rcbOriginHealthCvg.set_value("0");
                                    rcbOriginHealthCvg.set_text("B");
                                }
                            }
                if (args.get_columnUniqueName() == "ACTIVE_FLAG" || args.get_columnUniqueName() == "REPORT_ONLY_1094_FLAG" || args.get_columnUniqueName() == "AUTHOR_TRANS_FLAG" || args.get_columnUniqueName() == "AGG_ALE_GROUP_FLAG" || args.get_columnUniqueName() == "QOM_TRANS_RELIEF_FLAG" || args.get_columnUniqueName() == "QOM_FLAG" || args.get_columnUniqueName() == "SEC_4980H_TRANS_RELIEF_FLAG" || args.get_columnUniqueName() == "PER_OFFER_METH_FLAG") {
                    if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                        var element = document.createElement("input");
                        element.setAttribute("type", "checkbox");
                        element.setAttribute("disabled", "true");
                        element.style.textAlign = "center";
                        args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                        args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                    }
                }
                rgLocation_OnGridCreated($find("<%= rgLocation.ClientID %>"), '');
            }
                    
            function rgLocation_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "ACTIVE_FLAG") {
                    rgLocation_OnGridCreated($find("<%= rgLocation.ClientID %>"), '');
                }
            }

            function rgLocation_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.35;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHeight > dataHeight) {
                    scrollArea.style.height = dataHeight + 30 + "px";
                }
                else {
                    scrollArea.style.height = decideHeight + "px";
                }
                if (sender != undefined) {

                    var frozenScroll = $get(sender.get_id() + "_Frozen");
                    var allColumns = sender.get_masterTableView().get_columns();
                    var scrollLeftOffset = 0;
                    var allColumnsWidth = new Array;

                    for (var i = 0; i < allColumns.length; i++) {
                        allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                    }

                    $get(sender.get_id() + "_GridData").onscroll = function (e) {
                        for (var i = 0; i < allColumns.length; i++) {
                            if (!allColumns[i].get_visible()) {
                                scrollLeftOffset += allColumnsWidth[i];
                            }
                        }
                        var thisScrollLeft = this.scrollLeft;
                        this.scrollLeft = 0;
                        if (thisScrollLeft > 0) {
                            if ($find("rgLocation").GridDataDiv.clientWidth > 1000) {
                                frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                            }
                            else {
                                frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                            }
                        }
                        scrollLeftOffset = 0;
                    }
                }
            }

            function rgFTEEquivalents_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valFTEEquivalents")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rgLowestPremium_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valLowestPremium")) {
                        args.set_cancel(true);
                    }
                    else {
                        var Lowestpremium = $telerik.findControl(document, "rntbLowestPremium").get_value();
                        var MaxLimit = $telerik.findControl(document, "rntbMaxLimit").get_value();
                        if (MaxLimit < 0) {
                            alert("Max Limit should be in positive");
                            args.set_cancel(true);
                        }
                        else if (Lowestpremium < 0) {
                            alert("Lowest Premium should be in positive");
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "PerformInsert") {
                            if ($telerik.findControl(document, "rcbPremiumType").get_value() == "PERCENT" && (Lowestpremium > 100)) {
                                alert("Lowest Premium for percent should not be greater than 100");
                                args.set_cancel(true);
                            }
                        }
                        else if (($find("<%=rgLowestPremium.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PREMIUM_TYPE") == "PERCENT") && Lowestpremium > 100) {
                            alert("Lowest Premium for percent should not be greater than 100");
                            args.set_cancel(true);
                        }
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rgWaitingPeriod_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valWaitingPeriod")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rcbGroupSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var grp_id = sender.get_value();
                    var grpname = args.get_item().get_attributes().getAttribute("name");
                    document.getElementById("<%= hfSelGrpID.clientID%>").value = grp_id;
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    document.getElementById("<%= hfGrpName.ClientID %>").value = grpname;
                    document.getElementById("<%= btnSelLocation.ClientID %>").click();
                }
                else {
                    document.getElementById("<%= hfSelGrpID.ClientID %>").value = "";
                    BindEmptyGrid();
                }
            }

            function BindEmptyGrid() {
                var rgLocation = $find("<%= rgLocation.ClientID %>").get_masterTableView();
                rgLocation.set_virtualItemCount(0);
                rgLocation.set_dataSource(new Array());
                rgLocation.dataBind();
            }

            function imgSearchGrpnum_OnClientClicked(sender) {
                ucSearchGroup("g.corporate_flag='Y'", "N");
                return false;
            }

            function ucSearchGroupResult(grpNum, grpID, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById("<%= hfSelGrpID.clientID%>").value = grpID;
                $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(grpNum);
                $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                document.getElementById("<%= hfGrpName.ClientID %>").value = grpname;
                document.getElementById("<%= btnSelLocation.ClientID %>").click();
            }

            function cbAuthoritativeChangeinrgLocation() {
                if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_insertItem() != null) {
                    var l_child = $find("<%= rgLocation.ClientID %>").get_masterTableView().get_insertItem().cells[0].firstChild;
                    if (l_child != undefined) {
                        var btnALEMeb = l_child.id.replace("PerformInsertButton", "btnALEMeb");
                        document.getElementById(btnALEMeb).click();
                    }
                }
                else if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_editItems() != null) {
                    var l_childCtrl = $find("<%= rgLocation.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                    if (l_childCtrl != undefined) {
                        var btnALEMeb = l_childCtrl.id.replace("UpdateButton", "btnALEMeb");
                        document.getElementById(btnALEMeb).click();
                        return false;

                    }
                }
            }

            function AddNewRecordButtonForFTE_OnClientClick(sender, args) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter FTE Type");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function AddNewRecordButtonForLowPrm_OnClientClick(sender, args) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Lowest Premium");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function AddNewRecordButtonForWaitPrd_OnClientClick(sender, args) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Waiting Period");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }
            function rcbPremiumType_OnClientKeyPressing(sender, args) {
                if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                    sender.showDropDown();
                }
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            var AllowRowSelect = "Y";
            var SelectedIndex = "";

            function RadGrid_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowRowSelect = "Y";
                    }
                }
            }

            function rgLocation_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView())) {
                        alert("Please save or cancel the Changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowRowSelect = "Y";
                    }
                }
            }

            function RadGrid_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
               
            }

            function AddNewRecordButtonACAInfo_OnClientClick(sender) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
                if (document.getElementById("<%= hfSelGrpID.ClientID %>").value == 0) {
                    alert("Please select Group Num before enter Single FEIN (Group)");
                    return false;
                }
            }

            function AddNewRecordButtonLocation_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID %>").value == "") {
                    alert("Please select Group Num before enter FEIN");
                    return false;
                }
                $find('<%= rgLocation.ClientID%>').get_batchEditingManager().addNewRecord($find('<%= rgLocation.ClientID%>').get_masterTableView());
                AssignEmptyGrid($find("<%= rgSafeHarbor.ClientID %>"));
                AssignEmptyGrid($find("<%= rgACARepFundType.ClientID %>"));
                AssignEmptyGrid($find("<%= rgFTEEquivalents.ClientID %>"));
                AssignEmptyGrid($find("<%= rgACACoverage.ClientID %>"));
                AssignEmptyGrid($find("<%= rgLowestPremium.ClientID %>"));
                AssignEmptyGrid($find("<%= rgWaitingPeriod.ClientID %>"));
                AssignEmptyGrid($find("<%= rgPlanStartMonth.ClientID %>"));
                return false;
            }

            function GroupACA_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var usableHt = browserWinHeight - otherCtrlHt;
                var ScrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var DecidedHt = usableHt * 0.6;
                if (DecidedHt > dataHeight) {
                    ScrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    ScrollArea.style.height = DecidedHt + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    ScrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function AssignEmptyGrid(sender) {
                var masterTableView = sender.get_masterTableView();
                masterTableView.set_dataSource(new Array());
                masterTableView.dataBind();
                GroupACA_OnGridCreated(sender);
            }

            function MulipleFEINSaveChanges_OnClientClick() {
                var grid = $find("<%= rgLocation.ClientID %>");
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                return false;
            }

            function MulitipleFEINCancelChanges_OnClientClick() {
                var grid = $find("<%= rgLocation.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                return false;
            }

            //Safe Harbor
            function AddNewRecordButtonForSafeHarbor_OnClientClick(sender, args) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Safe Harbor");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function rgSafeHarbor_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valSafeHarbor")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function AddNewRecordButtonForACACoverage_OnClientClick(sender, args) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Offered Coverages");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function lnkGroupInfo_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID %>").value != "") {
                    PageMethods.GetAdditionalInfo(document.getElementById("<%= hfSelGrpID.ClientID %>").value, GetAdditionalInfoSuccess, GetAdditionalInfoFailure);
                }
                else {
                    alert("Please select Group Num before enter Additional Info");
                }
                return false;
            }
            //=============Rep Fund Type================//
            function rgACARepFundType_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valRepFundType")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function AddNewRecordButtonForFundType_OnClientClick(sender, args) {

                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Fund Type");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            //====================Plan Start Month================//
            function rgPlanStartMonth_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valPlanStartMonth")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function AddNewRecordButtonForPlanMonth_OnClientClick(sender) {
                if ($find("<%= rgLocation.ClientID %>") != null) {
                    if ($find("<%= rgLocation.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please enter FEIN before enter Plan Start Month");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }

            function rbtnCancel_OnClientClicked(sender, args) {
                var sel = window.document.getSelection();
                if (sel.rangeCount > 0 && sel.getRangeAt(0).getClientRects().length > 0) {
                    sel.removeAllRanges();
                }
                $find("<%= rwACAGroupInfo.ClientID %>").close();
            }


            function rbtnSave_OnClientClicked(sender, args) {
                $find("<%= ralpACAReportingSetup.ClientID %>").show("<%= tblGroupInfo.ClientID %>");
                var AllowTransformFlag = (document.getElementById("<%=cbAllowTransformFlag.ClientID %>").checked == true) ? "Y" : "N";
                var emailID = $find("<%=rtbEmailID.ClientID%>").get_value();
                var reConcerns = $find("<%=reConcerns.ClientID%>").get_html();
                PageMethods.AdditionalInfoSave(AllowTransformFlag, emailID, reConcerns, document.getElementById("<%= hfSelGrpID.ClientID %>").value, AdditionalInfoSaveSuccess, AdditionalInfoSaveFailure);
            }

            function AdditionalInfoSaveSuccess(result) {
                if (result == "SUCCESS") {
                    var sel = window.document.getSelection();
                    if (sel.rangeCount > 0 && sel.getRangeAt(0).getClientRects().length > 0) {
                        sel.removeAllRanges();
                    }
                    $find("<%= rwACAGroupInfo.ClientID %>").close();
                    document.getElementById("<%= lnkGroupInfo.ClientID %>").innerHTML = "Additional Info";
                }
                else {
                    alert(result);
                }
                $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblGroupInfo.ClientID %>");
            }

            function AdditionalInfoSaveFailure(result) {
                alert(result.get_message());
            }

            function rwACAGroupInfo_OnClientClose(sender, args) {
                $find("<%=rtbEmailID.ClientID%>").clear();
                $find("<%=reConcerns.ClientID%>").set_html("");
                document.getElementById("<%=cbAllowTransformFlag.ClientID %>").checked = true;
            }
            function rwACAGroupInfo_OnClientBeforeClose(sender, args) {
                var sel = window.document.getSelection();
                if (sel.rangeCount > 0 && sel.getRangeAt(0).getClientRects().length > 0) {
                    sel.removeAllRanges();
                }
            }
            function GetAdditionalInfoSuccess(AdditioanlInfoResult) {
                if (AdditioanlInfoResult.length > 0) {
                    if (AdditioanlInfoResult[0].ErrMsg == "SUCCESS") {
                        $find("<%=rtbEmailID.ClientID %>").set_value(AdditioanlInfoResult[0].emailID);
                        if (AdditioanlInfoResult[0].notes != null) {
                            $find("<%=reConcerns.ClientID %>").set_html(AdditioanlInfoResult[0].notes);
                        }
                        document.getElementById("<%=cbAllowTransformFlag.ClientID %>").checked = (AdditioanlInfoResult[0].allowTransformFlag == "Y") ? true : false;
                    }
                }

                $find("<%= rwACAGroupInfo.ClientID %>").show();
               
            }

            function GetAdditionalInfoFailure(AdditioanlInfoResult) {
                alert(AdditioanlInfoResult.get_message());
            }

            function imgbtnApply_OnClientClick(index, acaRepInfoID) {
                $find("<%= ralpACAReportingSetup.ClientID %>").show("<%= tblACAReportingSetup.ClientID %>");
                $find("<%=rgLocation.ClientID %>").clearSelectedItems();
                $find("<%=rgLocation.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(true);
                document.getElementById("<%=hfAcaRepInfoID.ClientID %>").value = acaRepInfoID;
                PageMethods.AffectedRecords(acaRepInfoID, AffectedRecordsSuccess, AffectedRecordsFailure);
                return false;
            }

            function AffectedRecordsSuccess(result) {
                var affectedRec = result.split("|")[0];
                var reportingYr = result.split("|")[1];
                var formType = result.split("|")[2];
                var FormTypeStatus = result.split("|")[3];

                if (affectedRec == "") {
                    alert("No Forms exists for current year " + reportingYr + " to apply changes ");
                    $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
                    return false;
                }
                if (confirm("This will overwrite the manually entered data in " + FormTypeStatus + " form.\n There are " + affectedRec + " record(s) found in " + formType + " forms. \n Are you sure you want to apply the changes for current year " + reportingYr + "?") == true) {
                    $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
                    PageMethods.ApplyChanges(document.getElementById("<%=hfAcaRepInfoID.ClientID %>").value, ApplyChangesSuccess, ApplyChangesFailure);
                }
                else {
                    $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
                    return false;
                }
                $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
            }

            function AffectedRecordsFailure(result) {
                $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
                alert(result.get_message());
            }

            function ApplyChangesSuccess(result) {
                if (result != "SUCCESS") {
                    alert(result);
                }
                else {
                    alert("Applied successfully");
                }
            }
            function ApplyChangesFailure(result) {
                alert(result.get_message());
            }

            function imgbtnGenerate_OnClientClick(index, acaRepInfoID) {
                $find("<%= ralpACAReportingSetup.ClientID %>").show("<%= tblACAReportingSetup.ClientID %>");
                $find("<%=rgLocation.ClientID %>").clearSelectedItems();
                $find("<%=rgLocation.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(true);
                PageMethods.RegenerateForm(acaRepInfoID, RegenerateFormSuccess, RegenerateFormFailure);
                return false;
            }

            function RegenerateFormSuccess(result) {
                var errMsg = result.split("|")[0];
                var reportYear = result.split("|")[1];

                if (errMsg.split("~")[0] == "FORM_IS_PRINTED") {
                    alert("Cannot regenerate, since the " + errMsg.split("~")[1] + " form is in Printed status. Please change as Mailed and try again");
                }
                else if (errMsg == "NO_FORMS_FOR_CURRENT_YEAR") {
                    alert("No Forms exists for current year " + reportYear + " to regenerate");
                }
                else if (errMsg == "SUCCESS") {
                    alert("Regeneration requested successfully for current year " + reportYear + " ");
                }
                else {
                    alert(errMsg);
                }
                $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
            }
            function RegenerateFormFailure(result) {
                $find("<%= ralpACAReportingSetup.ClientID %>").hide("<%= tblACAReportingSetup.ClientID %>");
                alert(result.get_message());
            }

            var selectItem = "";

            function rcbMonth_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item().get_value() != "Select")
                    args.get_item().set_text(args.get_item().get_value());
            }

            function rcbMonth_OnClientDropDownClosing(sender, args) {
                if (sender.get_selectedItem().get_value() != "Select") {
                    if (selectItem == sender.get_selectedItem().get_text().split(" ")[0]) {
                        sender.findItemByValue(selectItem).select();
                    }
                }
                sender.get_items().getItem(1).set_text("00");
                sender.get_items().getItem(2).set_text("01");
                sender.get_items().getItem(3).set_text("02");
                sender.get_items().getItem(4).set_text("03");
                sender.get_items().getItem(5).set_text("04");
                sender.get_items().getItem(6).set_text("05");
                sender.get_items().getItem(7).set_text("06");
                sender.get_items().getItem(8).set_text("07");
                sender.get_items().getItem(9).set_text("08");
                sender.get_items().getItem(10).set_text("09");
                sender.get_items().getItem(11).set_text("10");
                sender.get_items().getItem(12).set_text("11");
                sender.get_items().getItem(13).set_text("12");
            }
            function rcbMonth_OnClientDropDownOpening(sender, args) {
                if (sender.get_selectedItem().get_value() != "Select")
                    selectItem = sender.get_selectedItem().get_text();

                sender.get_items().getItem(1).set_text("00 - NONE");
                sender.get_items().getItem(2).set_text("01 - JAN");
                sender.get_items().getItem(3).set_text("02 - FEB");
                sender.get_items().getItem(4).set_text("03 - MAR");
                sender.get_items().getItem(5).set_text("04 - APR");
                sender.get_items().getItem(6).set_text("05 - MAY");
                sender.get_items().getItem(7).set_text("06 - JUN");
                sender.get_items().getItem(8).set_text("07 - JUL");
                sender.get_items().getItem(9).set_text("08 - AUG");
                sender.get_items().getItem(10).set_text("09 - SEP");
                sender.get_items().getItem(11).set_text("10 - OCT");
                sender.get_items().getItem(12).set_text("11 - NOV");
                sender.get_items().getItem(13).set_text("12 - DEC");
            }

            function rcbPremiumType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "PERCENT") {
                    $telerik.findControl(document, "rntbMaxLimit").disable();
                    $telerik.findControl(document, "rntbMaxLimit").set_value("0.0000");
                }
                else {
                    $telerik.findControl(document, "rntbMaxLimit").enable();
                }
                return false;
            }

            
        </script>
    </telerik:RadScriptBlock>
    </form>
    
</body>
</html>
