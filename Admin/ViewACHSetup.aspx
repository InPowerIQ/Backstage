<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewACHSetup.aspx.vb" Inherits="Admin_ViewACHSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmViewACHSetup" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="lpViewACHSetup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewACHSetup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewACHSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewACHSetup" LoadingPanelID="lpViewACHSetup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSites" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgAchEntities_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (160 > dataHeight) {
                        scrollarea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollarea.style.height = (230 * 0.67) + "px";
                    }
                }
                window.onresize = function () {
                    rgAchEntities_OnGridCreated($find("<%= rgAchEntities.ClientID%>"), ' ');
                }

                function rgOriginInfo_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (160 > dataHeight) {
                        scrollarea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollarea.style.height = (210 * 0.67) + "px";
                    }
                }
                window.onresize = function () {
                    rgOriginInfo_OnGridCreated($find("<%= rgOriginInfo.ClientID%>"), ' ');
                }

                function rgAchBanks_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 170;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewACHSetup" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsViewACHSetup" runat="server" ResolvedRenderMode="Classic"
                        OnTabClick="rtsViewACHSetup_TabClick" SelectedIndex="0" Width="100%" MultiPageID="rmpViewACHSetup">
                        <Tabs>
                            <telerik:RadTab runat="server" Text="ACH Entities" PageViewID="rpvACHEntities" PostBack="true"
                                Selected="True">
                            </telerik:RadTab>
                            <telerik:RadTab runat="server" Text="ACH Banks" PageViewID="rpvACHBanks" PostBack="true">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpViewACHSetup" runat="server" ResolvedRenderMode="Classic"
                        SelectedIndex="0">
                        <telerik:RadPageView ID="rpvACHEntities" runat="server">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <br />
                                        <telerik:RadGrid ID="rgAchEntities" runat="server" DataSourceID="edsACHEntities"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="true" AllowAutomaticDeletes="true"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Selecting AllowRowSelect="True" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                <ClientEvents OnGridCreated="rgAchEntities_OnGridCreated" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ACHEntities" />
                                            <MasterTableView AutoGenerateColumns="False" DataSourceID="edsACHEntities" EditMode="InPlace"
                                                CommandItemDisplay="Top" DataKeyNames="ACH_ENTITY_ID">
                                                <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="right" width="95%" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td align="right" width="95%" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                    CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td align="right" width="95%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITY_CODE column"
                                                        HeaderText="Code" SortExpression="ACH_ENTITY_CODE" UniqueName="ACH_ENTITY_CODE"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblACHEntCode" runat="server" Text='<%# Eval("ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESTINATION_NAME" FilterControlAltText="Filter DESTINATION_NAME column"
                                                        HeaderText="Destination Name" SortExpression="DESTINATION_NAME" UniqueName="DESTINATION_NAME"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDestName" runat="server" Text='<%# Eval("DESTINATION_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESTINATION_ROUTING_NUM" FilterControlAltText="Filter DESTINATION_ROUTING_NUM column"
                                                        HeaderText="Destination Routing Num" SortExpression="DESTINATION_ROUTING_NUM"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                        UniqueName="DESTINATION_ROUTING_NUM">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDestRoutNum" runat="server" Text='<%# Eval("DESTINATION_ROUTING_NUM") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="OFFSET_REQUIRED_FLAG" FilterControlAltText="Filter OFFSET_REQUIRED_FLAG column"
                                                        HeaderText="Offset Required?" AllowFiltering="false" SortExpression="OFFSET_REQUIRED_FLAG"
                                                        UniqueName="OFFSET_REQUIRED_FLAG">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chkOffsetReqFlag" runat="server" Checked='<%# IIF(Eval("OFFSET_REQUIRED_FLAG")="Y","True","False") %>'
                                                                Enabled="false" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRIP_CRLF_FLAG" FilterControlAltText="Filter STRIP_CRLF_FLAG column"
                                                        HeaderText="Strip CRLF?" SortExpression="STRIP_CRLF_FLAG" AllowFiltering="false"
                                                        UniqueName="STRIP_CRLF_FLAG">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chkStrpCrlfFlag" runat="server" Checked='<%# IIF(Eval("STRIP_CRLF_FLAG")="Y","True","False") %>'
                                                                Enabled="false" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ORIGIN_NAME" FilterControlAltText="Filter ACH_ORIGIN_NAME column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Default Origin Name"
                                                        SortExpression="ACH_ORIGIN_NAME" UniqueName="ACH_ORIGIN_NAME" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAchOrgName" runat="server" Text='<%# Eval("ACH_ORIGIN_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ORIGIN_ID" FilterControlAltText="Filter ACH_ORIGIN_ID column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Default Origin ID"
                                                        SortExpression="ACH_ORIGIN_ID" UniqueName="ACH_ORIGIN_ID" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAchOrgnId" runat="server" Text='<%# Eval("ACH_ORIGIN_ID") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsACHEntities" runat="server" ConnectionString="name=Entities"
                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="ACH_ENTITIES"
                                            EnableInsert="true" EnableDelete="true" EnableUpdate="true">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <br />
                                        <asp:Label ID="lblOriginInfo" runat="server" Text="Origin Info"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgOriginInfo" runat="server" DataSourceID="edsOriginInfo" GroupPanelPosition="Top"
                                            ResolvedRenderMode="Classic" AllowSorting="true" AllowAutomaticDeletes="true"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Selecting AllowRowSelect="True" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                <ClientEvents OnGridCreated="rgOriginInfo_OnGridCreated" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ACHOriginInfo" />
                                            <MasterTableView AutoGenerateColumns="False" DataSourceID="edsOriginInfo" EditMode="InPlace"
                                                CommandItemDisplay="Top" DataKeyNames="ACH_ORIG_INFO_ID">
                                                <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="right" width="95%" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td align="right" width="95%" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                    CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td width="10px">
                                                            </td>
                                                            <td align="right" width="95%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="ACH_ORIGIN_NAME" FilterControlAltText="Filter ACH_ORIGIN_NAME column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Origin Name"
                                                        SortExpression="ACH_ORIGIN_NAME" UniqueName="ACH_ORIGIN_NAME" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOriginName" runat="server" Text='<%# Eval("ACH_ORIGIN_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ORIGIN_ID" FilterControlAltText="Filter ACH_ORIGIN_ID column"
                                                        HeaderText="Origin ID" SortExpression="ACH_ORIGIN_ID" UniqueName="ACH_ORIGIN_ID"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAchOriginId" runat="server" Text='<%# Eval("ACH_ORIGIN_ID") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                                        HeaderText="Bank Account" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOtherDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_NUM" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_NUM column"
                                                        HeaderText="Account Num" SortExpression="BANK_ACCOUNTS.BNK_ACC_NUM" UniqueName="BANK_ACCOUNTS.BNK_ACC_NUM"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtxtAccNum" ReadOnly="true" runat="server" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_NUM") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.DESCRIPTION" FilterControlAltText="Filter BANK_ACCOUNTS.DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="BANK_ACCOUNTS.DESCRIPTION" UniqueName="BANK_ACCOUNTS.DESCRIPTION"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                                        <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsOriginInfo" runat="server" ConnectionString="name=Entities"
                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="ACH_ORIGIN_INFO"
                                            EnableInsert="true" EnableDelete="true" EnableUpdate="true" Include="BANK_ACCOUNTS">
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsBankAccounts" runat="server" ConnectionString="name=Entities"
                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="BANK_ACCOUNTS"
                                            OrderBy="it.BNK_ACC_CODE">
                                        </asp:EntityDataSource>
                                    </td>
                                    <td>
                                        <asp:HiddenField ID="hfBankId" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvACHBanks" runat="server">
                            <table>
                                <tr>
                                    <td>
                                        <br />
                                        <asp:Label ID="lblAchbanks" runat="server" Text="ACH Banks"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblACHBank" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAchBanks" runat="server" DataSourceID="edsAchBanks" GroupPanelPosition="Top"
                                            AllowSorting="true" AllowFilteringByColumn="true" AllowAutomaticDeletes="true"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" ResolvedRenderMode="Classic"
                                            Width="100%">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <ClientEvents OnGridCreated="rgAchBanks_OnGridCreated" />
                                                <Selecting AllowRowSelect="True" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ACHBanks" />
                                            <MasterTableView AutoGenerateColumns="False" DataSourceID="edsAchBanks" Width="100%"
                                                DataKeyNames="ACH_METHOD_ID">
                                                 <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                        AllowFiltering="false" HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chkActiveFlag" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                                Enabled="false" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITIES1.ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITIES1.ACH_ENTITY_CODE column"
                                                        HeaderText="Invoice" SortExpression="ACH_ENTITIES1.ACH_ENTITY_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="ACH_ENTITIES1.ACH_ENTITY_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHInvoice" runat="server" Text='<%# Eval("ACH_ENTITIES1.ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS1.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS1.BNK_ACC_CODE column"
                                                        HeaderText="Invoice Bank" SortExpression="BANK_ACCOUNTS1.BNK_ACC_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS1.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInvBnk" runat="server" Text='<%# Eval("BANK_ACCOUNTS1.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITIES.ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITIES.ACH_ENTITY_CODE column"
                                                        HeaderText="EE DD" SortExpression="ACH_ENTITIES.ACH_ENTITY_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="ACH_ENTITIES.ACH_ENTITY_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVendor" runat="server" Text='<%# Eval("ACH_ENTITIES.ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                                        HeaderText="EE DD Bank" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEEDDBnk" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITIES2.ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITIES2.ACH_ENTITY_CODE column"
                                                        HeaderText="Involuntary" SortExpression="ACH_ENTITIES2.ACH_ENTITY_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="ACH_ENTITIES2.ACH_ENTITY_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHInvol" runat="server" Text='<%# Eval("ACH_ENTITIES2.ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS2.BNK_ACC_CODE column"
                                                        HeaderText="Involuntary Bank" SortExpression="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS2.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInvolBnk" runat="server" Text='<%# Eval("BANK_ACCOUNTS2.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITIES3.ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITIES3.ACH_ENTITY_CODE column"
                                                        HeaderText="Other" SortExpression="ACH_ENTITIES3.ACH_ENTITY_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="ACH_ENTITIES3.ACH_ENTITY_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHOther" runat="server" Text='<%# Eval("ACH_ENTITIES3.ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS3.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS3.BNK_ACC_CODE column"
                                                        HeaderText="Other Bank" SortExpression="BANK_ACCOUNTS3.BNK_ACC_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS3.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOtherBnk" runat="server" Text='<%# Eval("BANK_ACCOUNTS3.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACH_ENTITIES4.ACH_ENTITY_CODE" FilterControlAltText="Filter ACH_ENTITIES4.ACH_ENTITY_CODE column"
                                                        HeaderText="Vendor" SortExpression="ACH_ENTITIES4.ACH_ENTITY_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="ACH_ENTITIES4.ACH_ENTITY_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAcHVendor" runat="server" Text='<%# Eval("ACH_ENTITIES4.ACH_ENTITY_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS4.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS4.BNK_ACC_CODE column"
                                                        HeaderText="Vendor Bank" SortExpression="BANK_ACCOUNTS4.BNK_ACC_CODE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="BANK_ACCOUNTS4.BNK_ACC_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVendorBnk" runat="server" Text='<%# Eval("BANK_ACCOUNTS4.BNK_ACC_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                        AllowFiltering="false" HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chkhfActiveFlag" runat="server" Enabled="false" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsAchBanks" runat="server" ConnectionString="name=Entities"
                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="ACH_METHODS"
                                            EnableInsert="true" EnableDelete="true" EnableUpdate="true" Include="ACH_ENTITIES,ACH_ENTITIES1,ACH_ENTITIES2,ACH_ENTITIES3,ACH_ENTITIES4,BANK_ACCOUNTS,BANK_ACCOUNTS1,BANK_ACCOUNTS2,BANK_ACCOUNTS3,BANK_ACCOUNTS4">
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsAchEntitiesMethods" runat="server" ConnectionString="name=Entities"
                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="ACH_ENTITIES"
                                            EnableInsert="true" EnableDelete="true" EnableUpdate="true">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
