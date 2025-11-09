<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucUserAccess.ascx.vb"
    Inherits="Tools_ucUserAccess" %>
<telerik:RadAjaxManagerProxy ID="ramUserAccess" runat="server">
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbUserAccess" runat="server">
    <script type="text/javascript" language="javascript">

        var browserWinHeight = document.getElementById("<%= hfBrowserHt.ClientID %>").value;
        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

        var rgUserAccessscrollPos;
        function rgUserAccessRules_OnScroll(sender, args) {
            rgUserAccessscrollPos = args.scrollTop;
        }

        function rgUserAccess_OnGridCreated(sender, args) {
            var scrollArea = $find("<%= rgUserAccess.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.5;
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgUserAccess.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                }
                scrollArea.scrollTop = rgUserAccessscrollPos;
            }
        }

        var AllowRowSelect = "Y";
        var SelectedIndex;

        function rgUserAccess_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgUserAccess_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "UserAccess") {
                    alert("Please save or cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgInteralUser_OnGridCreated(sender, args) {
            var scrollArea = $find("<%= rgInteralUser.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.9;
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgInteralUser.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                }
            }
        }

        function IntUserAddNewRcrdBn_OnClientClick(sender) {
            if ($find("<%=rgUserAccess.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select a Location");
                return false;
            }
        }

        function lnkIntUserCmdItmTxt_OnClientClick(sender) {
            if ($find("<%=rgUserAccess.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select a Location");
                return false;
            }
        }

        function rcbInternalUser_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }

        }

        function rcbInternalUser_OnClientItemsRequesting(sender, args) {
            args.get_context()["GRP_ID"] = "";
        }
    </script>
</telerik:RadScriptBlock>
<div id="divUserAccess" runat="server">
    <table id="tblUserAccess" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <asp:HiddenField ID="hfSaveChanges" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgUserAccess" runat="server" DataSourceID="edsUserAccess" GroupPanelPosition="Top"
                    ResolvedRenderMode="Classic" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                    AllowSorting="true" Width="70%" AllowAutomaticInserts="true" HeaderStyle-Font-Bold="true"
                    AllowFilteringByColumn="false">
                    <ClientSettings EnablePostBackOnRowClick="true">
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                        <ClientEvents OnGridCreated="rgUserAccess_OnGridCreated" OnRowClick="rgUserAccess_OnRowClick"
                            OnRowSelecting="rgUserAccess_OnRowSelecting" OnScroll="rgUserAccessRules_OnScroll" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" Width="100%" DataKeyNames="REP_LOC_ID"
                        AllowMultiColumnSorting="true" DataSourceID="edsUserAccess" CommandItemDisplay="Top">
                        <CommandItemTemplate>
                            <table id="tblUserAccItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="white-space: nowrap;">
                                        <asp:Label ID="lblAdminDocs" runat="server" Text="User Access" SkinID="NoBold"></asp:Label>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkUserClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkUserShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridTemplateColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                HeaderText="Location" SortExpression="REP_LOC_CODE" UniqueName="REP_LOC_CODE"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <ItemTemplate>
                                    <asp:Label ID="lblLocation" runat="server" Text='<%# Eval("REP_LOC_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="42%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="42%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="42%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="42%" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsUserAccess" runat="server" DefaultContainerName="EntitiesUserAccess"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="REPORTING_LOCATIONS" OrderBy="it.REP_LOC_CODE asc">
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgInteralUser" runat="server" CellSpacing="0" GridLines="None"
                    AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                    HeaderStyle-Font-Bold="true" Width="55%" AllowFilteringByColumn="false" AllowSorting="true">
                    <ClientSettings>
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        <ClientEvents OnGridCreated="rgInteralUser_OnGridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <ValidationSettings ValidationGroup="vgInternalUsers" />
                    <MasterTableView AutoGenerateColumns="False" Width="100%" DataKeyNames="PORT_USER_LOC_ID"
                        AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace">
                        <CommandItemSettings AddNewRecordText="Add Internal User" />
                        <CommandItemTemplate>
                            <table id="tblIntUserItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Internal User" CommandName="InitInsert" OnClientClick="return IntUserAddNewRcrdBn_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkIntUserCmdItmTxt" OnClientClick="return lnkIntUserCmdItmTxt_OnClientClick(this);"
                                            CommandName="InitInsert" runat="server" ToolTip="Add Internal User" Text="Add Internal User"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkIntUserClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkIntUserShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter UserEditCmdClmn column"
                                UniqueName="UserEditCmdClmn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="10%" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="PORTAL_USERS.USERNAME" FilterControlAltText="Filter PORTAL_USERS.USERNAME column"
                                HeaderText="Username" SortExpression="PORTAL_USERS.USERNAME" UniqueName="USERNAME"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbInternalUser" runat="server" TabIndex="1" Width="330px"
                                        EnableLoadOnDemand="true" AutoPostBack="false" EmptyMessage="Select" DataTextField="USERNAME"
                                        DataValueField="PORT_USER_ID" OnClientItemsRequesting="rcbInternalUser_OnClientItemsRequesting"
                                        Filter="StartsWith" OnClientKeyPressing="rcbInternalUser_OnClientKeyPressing"
                                        OnItemsRequested="rcbInternalUser_OnItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                        MarkFirstMatch="true">
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfUsername" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvInternalUser" runat="server" ControlToValidate="rcbInternalUser"
                                        Display="Dynamic" ValidationGroup="vgInternalUsers" ErrorMessage="Please select Username"
                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblUsername" runat="server" Text='<%# Eval("PORTAL_USERS.USERNAME") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="85%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="UserDelCmdClmn" ConfirmTextFormatString="Are you sure you want to delete the Interal User - {0}?"
                                ConfirmTextFields="PORTAL_USERS.USERNAME">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsInteralUser" runat="server" DefaultContainerName="EntitiesUserAccess"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="PORTAL_USER_LOCATIONS" OrderBy="it.PORTAL_USERS.USERNAME" Include="PORTAL_USERS">
                    <InsertParameters>
                        <asp:ControlParameter ControlID="rgUserAccess" DbType="Int32" Name="REP_LOC_ID" PropertyName="SelectedValue" />
                        <asp:Parameter Name="PORT_USER_ID" DbType="Int32" />
                    </InsertParameters>
                </asp:EntityDataSource>
                <asp:SqlDataSource ID="sdsInternalUser" runat="server" ProviderName="System.Data.OracleClient">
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
