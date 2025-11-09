<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPortalUsers.ascx.vb"
    Inherits="Tools_ucPortalUsers" %>
<telerik:RadAjaxManagerProxy ID="ramPortalUsers" runat="server">
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbPortalUsers" runat="server">
    <script type="text/javascript" language="javascript">

        var browserWinHeight = document.getElementById("<%= hfBrowserHt.ClientID %>").value;


        var rgPortalUsersPos;
        function rgPortalUsers_OnScroll(sender, args) {

            rgPortalUsersPos = args.scrollTop;
        }

        function rgPortalUsers_OnGridCreated() {
            var scrollArea = $find("<%= rgPortalUsers.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.7;
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgPortalUsers.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                }
                scrollArea.scrollTop = rgPortalUsersPos;
            }
        }

        var AllowRowSelect = "Y";
        var SelectedIndex;

        function rgPortalUsers_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgPortalUsers_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%=hfSaveChange.ClientID %>").value == "PortalUser") {
                    alert("Please save or cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgRoles_OnGridCreated() {
            var scrollArea = $find("<%= rgRoles.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.55;
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgRoles.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 25 + "px";
                }

                else {

                    scrollArea.style.height = provdecidedHt + "px";
                }

            }
        }

        function rcbRole_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbRole = sender.get_id();
            var senderID = sender.get_element().id;
            var RoleDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML
            document.getElementById(senderID.replace("rcbRole", "lblRoleDesc")).innerHTML = RoleDesc;
        }

        function rcbRole_OnClientKeyPressing(sender, eventArgs) {
            if (sender.get_highlightedItem() != null) {
                if (eventArgs.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbRole_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                var lblRoleDesc = document.getElementById(sender.get_id().replace("rcbRole", "lblRoleDesc")).innerHTML;
                lblRoleDesc.value = "";
            }
        }

        function RoleAddNewRcrdBn_OnClientClick(sender) {
            if ($find("<%=rgPortalUsers.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Username");
                return false;
            }
        }

        function lnkRoleCmdItmTxt_OnClientClick(sender) {
            if ($find("<%=rgPortalUsers.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Username");
                return false;
            }
        }
    
    </script>
</telerik:RadScriptBlock>
<div id="divPortalUsers" runat="server">
    <table id="tblPortalUsers" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <asp:HiddenField ID="hfSaveChange" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgPortalUsers" runat="server" DataSourceID="sdsPortalUsers"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                    AllowSorting="True" Width="55%" AutoGenerateColumns="False" HeaderStyle-HorizontalAlign="Center"
                    GridLines="None" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false">
                    <ClientSettings>
                        <ClientEvents OnGridCreated="rgPortalUsers_OnGridCreated" OnRowClick="rgPortalUsers_OnRowClick"
                            OnRowSelecting="rgPortalUsers_OnRowSelecting" OnScroll="rgPortalUsers_OnScroll" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" SaveScrollPosition="true" />
                    </ClientSettings>
                    <GroupingSettings CaseSensitive="false" />
                    <MasterTableView DataSourceID="sdsPortalUsers" AutoGenerateColumns="False" DataKeyNames="PORT_USER_ID"
                        AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                        <CommandItemTemplate>
                            <table id="tblPortUserItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="white-space: nowrap;">
                                        <asp:Label ID="lblPortalUsers" runat="server" Text="Portal Users" SkinID="NoBold"></asp:Label>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkPortUserClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkPortUserShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridTemplateColumn DataField="USERNAME" HeaderText="Username" SortExpression="USERNAME"
                                AutoPostBackOnFilter="true" UniqueName="USERNAME" FilterControlAltText="Filter USERNAME column"
                                FilterControlWidth="60%">
                                <ItemTemplate>
                                    <asp:Label ID="lblUsername" runat="server" Text='<%# Eval("USERNAME") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="40%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="40%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                FilterControlWidth="25%" HeaderText="Active Flag?" SortExpression="ACTIVE_FLAG"
                                UniqueName="ACTIVE_FLAG" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbActiveFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                        OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" Width="80px"
                                        OnClientKeyPressing="rcbRole_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                        <script type="text/javascript">
                                            function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                </FilterTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbActiveFlag" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                        Enabled="false" />
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="11%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="11%" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:SqlDataSource ID="sdsPortalUsers" runat="server" ProviderName="System.Data.OracleClient">
                </asp:SqlDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgRoles" runat="server" CellSpacing="0" GroupPanelPosition="Top"
                    HeaderStyle-Font-Bold="true" resolvedrendermode="Classic" Width="85%" AllowAutomaticDeletes="true"
                    AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false"
                    AllowSorting="true">
                    <ValidationSettings ValidationGroup="vgRoles" />
                    <ClientSettings>
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="131px" />
                        <ClientEvents OnGridCreated="rgRoles_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PORT_USER_ROLE_ID"
                        AllowMultiColumnSorting="true" EditMode="InPlace">
                        <CommandItemSettings AddNewRecordText="Add Role" />
                        <CommandItemTemplate>
                            <table id="tblRoleItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Role" CommandName="InitInsert" OnClientClick="return RoleAddNewRcrdBn_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkRoleCmdItmTxt" OnClientClick="return lnkRoleCmdItmTxt_OnClientClick(this);"
                                            CommandName="InitInsert" runat="server" ToolTip="Add Role" Text="Add Role" SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkRoleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkRoleShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="RolesEditCmdClmn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="PORTAL_ROLES.PORT_ROLE" FilterControlAltText="Filter PORTAL_ROLES.PORT_ROLE column"
                                HeaderText="Role" SortExpression="PORTAL_ROLES.PORT_ROLE" UniqueName="PORTAL_ROLES.PORT_ROLE"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                <ItemTemplate>
                                    <asp:Label ID="lblRole" runat="server" Text='<%# Eval("PORTAL_ROLES.PORT_ROLE") %>'
                                        SkinID="NoBold" />
                                </ItemTemplate>
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbRole" runat="server" TabIndex="1" Width="95%" AutoPostBack="false"
                                        DataSourceID="sdsRole" EmptyMessage="Select" DataTextField="PORT_ROLE" DataValueField="PORT_ROLE_ID"
                                        ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="rcbRole_OnClientKeyPressing"
                                        OnClientSelectedIndexChanged="rcbRole_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbRole_OnClientDropDownClosed"
                                        DropDownWidth="500px" HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("PORT_ROLE_ID") %>'>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px">
                                                        <asp:Label ID="lblRole" runat="server" Text="Role"></asp:Label>
                                                    </td>
                                                    <td align="left" width="100px">
                                                        <asp:Label ID="lblApplication" runat="server" Text="Application"></asp:Label>
                                                    </td>
                                                    <td align="left" width="300px">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px">
                                                        <asp:Label ID="lblITRole" runat="server" Text='<%#Eval("PORT_ROLE") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="left" width="100px">
                                                        <asp:Label ID="lblITApp" runat="server" Text='<%#Eval("APPLICATION_NAME") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="left" width="300px">
                                                        <asp:Label ID="lblITDesc" runat="server" Text='<%#Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfRoles" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvRoles" runat="server" Display="Dynamic" ControlToValidate="rcbRole"
                                        ValidationGroup="vgRoles" ErrorMessage="Please select Role" ForeColor="Red"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Wrap="true" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="30%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="PORTAL_ROLES.DESCRIPTION" FilterControlAltText="Filter PORTAL_ROLES.DESCRIPTION column"
                                HeaderText="Description" SortExpression="PORTAL_ROLES.DESCRIPTION" UniqueName="PORTAL_ROLES.DESCRIPTION"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblRoleDesc" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("PORTAL_ROLES.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55%" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55%" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="RolesDelCmdClmn"
                                ConfirmTextFormatString="Are you sure you want to delete the Role - {0}?" ConfirmTextFields="PORTAL_ROLES.PORT_ROLE">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsRoles" runat="server" DefaultContainerName="EntitiesPortalUsers"
                    EnableDelete="True" EnableFlattening="False" OrderBy="it.PORTAL_ROLES.PORT_ROLE"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="PORTAL_USER_ROLES" Include="PORTAL_ROLES">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="rgPortalUsers" DbType="Int32" Name="PORT_USER_ID"
                            PropertyName="SelectedValue" />
                    </InsertParameters>
                </asp:EntityDataSource>
                <asp:SqlDataSource ID="sdsRole" runat="server" ProviderName="System.Data.OracleClient">
                </asp:SqlDataSource>
            </td>
        </tr>
    </table>
    <table>
        <tr>
            <td>
                <asp:HiddenField ID="hfApplicationName" runat="server" />
                <asp:HiddenField ID="hfGrpId" runat="server" />
                <asp:HiddenField ID="hfBrowserHt" runat="server" />
            </td>
        </tr>
    </table>
</div>
