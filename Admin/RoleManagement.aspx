<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RoleManagement.aspx.vb"
    Inherits="Admin_RoleManagement" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<style type="text/css">
</style>
<body>
    <form id="fmRoleManagement" runat="server">
    <telerik:RadScriptManager ID="rsmRleManag" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRleMang" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampRleMang" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblRoleManagement">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRoleManagement" LoadingPanelID="ralpRleMang" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRleManage" runat="server">
        <script language="javascript" type="text/javascript">
            var OrgRolesRowIndex;
            var AllowRowSelect = "Y";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgUserRoles_OnCommand(sender, args) {
                if (args.get_commandName() == "InitInsert") {
                    if ($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add the Organization Role before adding the User Role.");
                        args.set_cancel(true);
                        return false;
                    }
                }
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgUserRleName")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
                else if (args.get_commandName() == "Edit") {
                    if (($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgOrgRoles.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel User Roles Changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgViewRule_OnCommand(sender, args) {
                if (args.get_commandName() == "InitInsert") {
                    if ($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add the Organization Role before adding the View Rule.");
                        args.set_cancel(true);
                        return false;
                    }
                }
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgViewRule")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
                else if (args.get_commandName() == "Edit") {
                    if (($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgOrgRoles.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel View Rules Changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgOrgRoles_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("VgRoleMgmt")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
                else if (args.get_commandName() == "Edit") {
                    if (($find("<%= rgUserRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUserRoles.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel User Roles Changes");
                        args.set_cancel(true);
                    }

                    else if (($find("<%= rgViewRule.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgViewRule.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel View Rules Changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgOrgRoles_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (320 > dataHeight) {

                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = (320 * 0.67) + "px";
                }
                if ($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var compareHt = window.innerHeight;
                if (sender.get_id() == "rgUserRoles") {
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }
                    if ($find("<%= rgUserRoles.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgUserRoles.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                if (sender.get_id() == "rgViewRule") {
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }
                    if ($find("<%= rgViewRule.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgViewRule.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

            }

            function rtsRoleMgmt_OnClientTabSelected(sender, args) {
                if (sender.findTabByValue("UserRoles").get_selected()) {
                    GridCreated($find("<%= rgUserRoles.ClientID %>"), '');
                }

                if (sender.findTabByValue("ViewRules").get_selected()) {
                    GridCreated($find("<%= rgViewRule.ClientID %>"), '');
                }
            }

            function rcbOrgUsers_OnClientSelectedIndexChanged(sender, eventArgs) {
                var rcbUserName = sender.get_id();
                var senderID = sender.get_element().id;
                var lblLastNameData = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(senderID.replace("rcbOrgUsers", "lblEditLastName")).innerHTML = lblLastNameData;
                var lblFstNameData = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                document.getElementById(senderID.replace("rcbOrgUsers", "lblEditFirstName")).innerHTML = lblFstNameData;
                var lblMidData = eventArgs.get_item().get_element().getElementsByTagName("span")[3].innerHTML;
                document.getElementById(senderID.replace("rcbOrgUsers", "lblEditMIName")).innerHTML = lblMidData;
            }

            function rcbGroups_OnClientSelectedIndexChanged(sender, eventArgs) {
                var rcbGrp = sender.get_id();
                var senderID = sender.get_element().id;
                var lblGrpNameData = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(senderID.replace("rcbGroups", "lblEditGrpName")).innerHTML = lblGrpNameData;
            }

            function imgOrgRoles_OnClientClick(sender, args) {
                if (($find("<%= rgUserRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUserRoles.ClientID %>").get_editItems().length > 0)) {
                    alert("Please save or cancel User Roles Changes");
                    return false;
                }

                else if (($find("<%= rgViewRule.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgViewRule.ClientID %>").get_editItems().length > 0)) {
                    alert("Please save or cancel View Rules Changes");
                    return false;
                }

            }

            function imgUsrRoles_OnClientClick(sender, args) {
                if ($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please save or cancel Organization Roles Changes");
                    return false;
                }
                else if (($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgOrgRoles.ClientID %>").get_editItems().length > 0)) {
                    alert("Please save or cancel Organization Roles Changes");
                    return false;
                }
            }

            function imgViewRul_OnClientClick(sender, args) {
                if ($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please save or cancel View Rules Changes");
                    return false;
                }
                else if (($find("<%= rgOrgRoles.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgOrgRoles.ClientID %>").get_editItems().length > 0)) {
                    alert("Please save or cancel View Rules Changes");
                    return false;
                }
            }

            function rgOrgRoles_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    OrgRolesRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function rgOrgRoles_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    if (($find("<%= rgUserRoles.ClientID %>").get_editItems().length > 0) || ($find("<%= rgUserRoles.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the User Roles Changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[OrgRolesRowIndex].set_selected(true);
                        AllowRowSelect = "Y"
                    }
                    else if (($find("<%= rgViewRule.ClientID %>").get_editItems().length > 0) || ($find("<%= rgViewRule.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the View Rules Changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[OrgRolesRowIndex].set_selected(true);
                        AllowRowSelect = "Y"
                    }
                }
            }

            function rcbGroups_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblRoleManagement" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfPortalLinkEdit" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblRoleMgmt" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgOrgRoles" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                    AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsOrgRoles"
                                    GridLines="None" AllowFilteringByColumn="false" Width="90%">
                                    <ValidationSettings ValidationGroup="VgRoleMgmt" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="True"></Selecting>
                                        <ClientEvents OnGridCreated="rgOrgRoles_OnGridCreated" OnRowSelecting="rgOrgRoles_OnRowSelecting"
                                            OnCommand="rgOrgRoles_OnCommand" OnRowClick="rgOrgRoles_OnRowClick" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="RLE_ID" DataSourceID="edsOrgRoles"
                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                        <CommandItemSettings AddNewRecordText="Add Organization Roles" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Organization Roles" CommandName="InitInsert" OnClientClick="return imgOrgRoles_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgOrgRoles_OnClientClick(this);"
                                                            CommandName="InitInsert" ToolTip="Add Organization Roles" Text="Add Organization Roles"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 60px">
                                                        <asp:LinkButton ID="lnkOrgzRolesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkOrgzRoleshowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 20px;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <RowIndicatorColumn Visible="True" FilterControlAltText="Filter RowIndicator column">
                                            <HeaderStyle Width="20px"></HeaderStyle>
                                        </RowIndicatorColumn>
                                        <ExpandCollapseColumn Visible="True" FilterControlAltText="Filter ExpandColumn column">
                                            <HeaderStyle Width="20px"></HeaderStyle>
                                        </ExpandCollapseColumn>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter RoleMgmtEdit column"
                                                UniqueName="RoleMgmtEdit">
                                                <HeaderStyle Font-Bold="False" Wrap="False" Width="10px" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="10px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                HeaderText="Name" SortExpression="NAME" UniqueName="NAME" ShowSortIcon="False"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRoleName" runat="server" Width="60%" Text='<%# Bind("NAME") %>'
                                                        Style="text-transform: uppercase" MaxLength="40" TabIndex="1">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImpRoleName" runat="server" SkinID="clserror" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvRoleName" runat="server" ControlToValidate="rtbRoleName"
                                                        ForeColor="Red" ErrorMessage="Please enter Role Name" ValidationGroup="VgRoleMgmt"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRoleName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRoleDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        Width="90%" Style="text-transform: uppercase" MaxLength="60" TabIndex="2">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvRoleDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvRoleDesc" runat="server" ControlToValidate="rtbRoleDesc"
                                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="VgRoleMgmt"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="40px" Wrap="false" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="40px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RLE_TYPE" FilterControlAltText="Filter RLE_TYPE column"
                                                HeaderText="Role Type" SortExpression="RLE_TYPE" UniqueName="RLE_TYPE" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRoleType" runat="server" SelectedValue='<%# Bind("RLE_TYPE") %>'
                                                        Width="50%" TabIndex="3" OnClientKeyPressing="rcbGroups_OnClientKeyPressing"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="Data" Value="ODR" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Event" Value="OER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblRoleType" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvRoleType" runat="server" ControlToValidate="rcbRoleType"
                                                        ErrorMessage="Please select Role Type" ForeColor="Red" ValidationGroup="VgRoleMgmt"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRoleType" runat="server" Text='<%# Eval("RLE_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="VIEW_ALL_DATA_FLAG" FilterControlAltText="Filter VIEW_ALL_DATA_FLAG column"
                                                HeaderText="View All Data?" SortExpression="VIEW_ALL_DATA_FLAG" UniqueName="VIEW_ALL_DATA_FLAG"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="40%">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbVwAlData" runat="server" Checked='<%# IIF(Eval("VIEW_ALL_DATA_FLAG")="Y","True","False") %>'
                                                        TabIndex="4" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbVwAlData" runat="server" TabIndex="4" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbVwAlData" runat="server" Checked='<%# IIF(Eval("VIEW_ALL_DATA_FLAG")="Y","TRUE","FALSE") %>'
                                                        Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ALLOW_ALL_EVENTS_FLAG" FilterControlAltText="Filter ALLOW_ALL_EVENTS_FLAG column"
                                                HeaderText="Allow All Events?" SortExpression="ALLOW_ALL_EVENTS_FLAG" UniqueName="ALLOW_ALL_EVENTS_FLAG"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="40%">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbAwAlEvents" runat="server" Checked='<%# IIF(Eval("ALLOW_ALL_EVENTS_FLAG")="Y","True","False") %>'
                                                        TabIndex="5" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbAwAlEvents" runat="server" TabIndex="5" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAwAlEvents" runat="server" Checked='<%# IIF(Eval("ALLOW_ALL_EVENTS_FLAG")="Y","TRUE","FALSE") %>'
                                                        Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DEFAULT_ROLE_FLAG" FilterControlAltText="Filter DEFAULT_ROLE_FLAG column"
                                                HeaderText="Default Role?" SortExpression="DEFAULT_ROLE_FLAG" UniqueName="DEFAULT_ROLE_FLAG"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="40%">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultRole" runat="server" Checked='<%# IIF(Eval("DEFAULT_ROLE_FLAG")="Y","True","False") %>'
                                                        TabIndex="6" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultRole" runat="server" TabIndex="6" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultRole" runat="server" Checked='<%# IIF(Eval("DEFAULT_ROLE_FLAG")="Y","TRUE","FALSE") %>'
                                                        Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter RoleMgmtDelete column"
                                                UniqueName="RoleMgmtDelete" ConfirmTextFormatString="Are you sure want to delete this Organization Roles - {0}?"
                                                ConfirmTextFields="NAME">
                                                <HeaderStyle Wrap="false" Width="10px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                        <EditFormSettings>
                                            <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="RoleMgmtEdit">
                                            </EditColumn>
                                        </EditFormSettings>
                                    </MasterTableView>
                                    <FilterMenu EnableImageSprites="False">
                                        <WebServiceSettings>
                                            <ODataSettings InitialContainerName="">
                                            </ODataSettings>
                                        </WebServiceSettings>
                                    </FilterMenu>
                                    <HeaderContextMenu CssClass="GridContextMenu GridContextMenu_Default">
                                        <WebServiceSettings>
                                            <ODataSettings InitialContainerName="">
                                            </ODataSettings>
                                        </WebServiceSettings>
                                    </HeaderContextMenu>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsOrgRoles" runat="server" DefaultContainerName="TreatiesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="ORGANIZATION_ROLES" OnInserting="edsOrgRoles_CUDFunction" OnUpdating="edsOrgRoles_CUDFunction">
                                    <InsertParameters>
                                        <asp:Parameter Name="VIEW_ALL_DATA_FLAG" DbType="String" />
                                        <asp:Parameter Name="ALLOW_ALL_EVENTS_FLAG" DbType="String" />
                                        <asp:Parameter Name="DEFAULT_ROLE_FLAG" DbType="String" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="VIEW_ALL_DATA_FLAG" DbType="String" />
                                        <asp:Parameter Name="ALLOW_ALL_EVENTS_FLAG" DbType="String" />
                                        <asp:Parameter Name="DEFAULT_ROLE_FLAG" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsRoleMgmt" runat="server" MultiPageID="rmpRoleMgmt" SelectedIndex="0"
                                    OnClientTabSelected="rtsRoleMgmt_OnClientTabSelected" AutoPostBack="false">
                                    <Tabs>
                                        <telerik:RadTab Text="User Role" PageViewID="rpvUserRole" Selected="true" Value="UserRoles"
                                            runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="View Rule" PageViewID="rpvViewRule" runat="server" Value="ViewRules">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpRoleMgmt" runat="server" SelectedIndex="0">
                                    <telerik:RadPageView ID="rpvUserRole" runat="server">
                                        <telerik:RadGrid ID="rgUserRoles" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                            AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsUserRole" Width="70%"
                                            GridLines="None" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ValidationSettings ValidationGroup="vgUserRleName" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="rgUserRoles_OnCommand" OnGridCreated="GridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="USR_RLE_ID" DataSourceID="edsUserRole"
                                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                                <NoRecordsTemplate>
                                                    <div align="center">
                                                        No records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemSettings ExportToPdfText="Export to PDF" AddNewRecordText="Add User Roles">
                                                </CommandItemSettings>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add User Roles" CommandName="InitInsert" OnClientClick="return imgUsrRoles_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgUsrRoles_OnClientClick(this);"
                                                                    CommandName="InitInsert" ToolTip="Add Organization Roles" Text="Add User Roles"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkUsrRolesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkUsrRoleshowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="UserRoleEditColumn">
                                                        <HeaderStyle Width="50px" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="False" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.USERNAME" DataType="System.String"
                                                        FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column" HeaderText="UserName"
                                                        SortExpression="ORGANIZATION_USERS.USERNAME" UniqueName="UserName" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbOrgUsers" runat="server" SelectedValue='<%# Bind("ORG_USR_ID") %>'
                                                                OnClientSelectedIndexChanged="rcbOrgUsers_OnClientSelectedIndexChanged" DropDownWidth="550px"
                                                                DataSourceID="edsOrgUsers" DataTextField="USERNAME" DataValueField="ORG_USR_ID"
                                                                EmptyMessage="Select" Width="150px" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                                ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="rcbGroups_OnClientKeyPressing"
                                                                TabIndex="1">
                                                                <HeaderTemplate>
                                                                    <table width="550px" runat="server">
                                                                        <tr>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblOrgUser" runat="server" Text="User Name" Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblLastName" runat="server" Text="Last Name" Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name" Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblMidInit" runat="server" Text="MI" Width="150px"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table runat="server">
                                                                        <tr>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblUserNameData" runat="server" SkinID="NoBold" Text='<%# Eval("USERNAME") %>'
                                                                                    Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblLastNameData" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'
                                                                                    Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblFstNameData" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'
                                                                                    Width="150px"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblMidData" runat="server" SkinID="NoBold" Text='<%# Eval("MIDDLE_INITIAL") %>'
                                                                                    Width="150px"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblUserRleName" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvUserRleName" runat="server" ControlToValidate="rcbOrgUsers"
                                                                ErrorMessage="Please select User Name" ForeColor="Red" ValidationGroup="vgUserRleName"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblUserName" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.LAST_NAME" FilterControlAltText="Filter ORGANIZATION_USERS.LAST_NAME column"
                                                        HeaderText="Last Name" SortExpression="ORGANIZATION_USERS.LAST_NAME" UniqueName="LastName"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditLastName" runat="server" SkinID="NoBold" TabIndex="2"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRleLastName" runat="server" SkinID="NoBold" Text='<%#Eval("ORGANIZATION_USERS.LAST_NAME")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.FIRST_NAME" FilterControlAltText="Filter ORGANIZATION_USERS.FIRST_NAME column"
                                                        HeaderText="First Name" SortExpression="ORGANIZATION_USERS.FIRST_NAME" UniqueName="FirstName"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditFirstName" runat="server" SkinID="NoBold" TabIndex="3"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRleFirstName" runat="server" SkinID="NoBold" Text='<%#Eval("ORGANIZATION_USERS.FIRST_NAME")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.MIDDLE_INITIAL" FilterControlAltText="Filter ORGANIZATION_USERS.MIDDLE_INITIAL column"
                                                        HeaderText="MI" SortExpression="ORGANIZATION_USERS.MIDDLE_INITIAL" UniqueName="MiddleIntial"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditMIName" runat="server" SkinID="NoBold" TabIndex="4"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRleMiddleInit" runat="server" SkinID="NoBold" Text='<%#Eval("ORGANIZATION_USERS.MIDDLE_INITIAL")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                        <ItemStyle VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="UserRoleDeletColumn" ConfirmTextFormatString="Are you sure want to delete this User Roles - {0}?"
                                                        ConfirmTextFields="ORGANIZATION_USERS.USERNAME">
                                                        <HeaderStyle Width="40px" />
                                                        <ItemStyle HorizontalAlign="Center" Width="40px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="UserRoleEditColumn">
                                                    </EditColumn>
                                                </EditFormSettings>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvViewRule" runat="server">
                                        <telerik:RadGrid ID="rgViewRule" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                            AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsViewRule" GridLines="None"
                                            Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ValidationSettings ValidationGroup="vgViewRule" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="rgViewRule_OnCommand" OnGridCreated="GridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="VR_ID" DataSourceID="edsViewRule"
                                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                                <NoRecordsTemplate>
                                                    <div align="center">
                                                        No records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemSettings AddNewRecordText="Add View Rules" />
                                                <CommandItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 1%">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add View Rules" CommandName="InitInsert" OnClientClick="return imgViewRul_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 85%;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgViewRul_OnClientClick(this);"
                                                                    CommandName="InitInsert" ToolTip="Add Organization Roles" Text="Add View Rules"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 6%;">
                                                                <asp:LinkButton ID="lnkViewRulClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 6%;">
                                                                <asp:LinkButton ID="lnkViewRulshowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 2%;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ViewRuleEditColumn">
                                                        <HeaderStyle HorizontalAlign="Center" Width="25px" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" Width="25px" VerticalAlign="Top" Wrap="False" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="INCLUDE_EXCLUDE_INDICATOR" FilterControlAltText="Filter INCLUDE_EXCLUDE_INDICATOR column"
                                                        HeaderText="Inc/Exclude" SortExpression="INCLUDE_EXCLUDE_INDICATOR" UniqueName="INCLUDE_EXCLUDE_INDICATOR"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbIncExc" runat="server" SelectedValue='<%# Bind("INCLUDE_EXCLUDE_INDICATOR") %>'
                                                                Width="100px" HighlightTemplatedItems="true" AppendDataBoundItems="true" TabIndex="1"
                                                                MarkFirstMatch="true" OnClientKeyPressing="rcbGroups_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                Filter="StartsWith">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="Include" Value="I" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Exclude" Value="E" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblInEx" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvIncExc" runat="server" ControlToValidate="rcbIncExc"
                                                                ErrorMessage="Please select Include Exclude Indicator" ForeColor="Red" ValidationGroup="vgViewRule"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblIncExc" runat="server" Text='<%# IIF(Eval("INCLUDE_EXCLUDE_INDICATOR")="I","Include","Exclude") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="60px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter GROUPS.GRP_NUM column" HeaderText="Group"
                                                        UniqueName="Grp" DataField="GROUPS.GRP_NUM" SortExpression="GROUPS.GRP_NUM" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbGroups" runat="server" DataSourceID="edsGroups" DataTextField="GRP_NUM"
                                                                DataValueField="GRP_ID" HighlightTemplatedItems="true" DropDownWidth="500px"
                                                                EmptyMessage="Select" Width="100px" SelectedValue='<%# Bind("GRP_ID") %>' OnClientSelectedIndexChanged="rcbGroups_OnClientSelectedIndexChanged"
                                                                MarkFirstMatch="true" TabIndex="2" OnClientKeyPressing="rcbGroups_OnClientKeyPressing"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                                <HeaderTemplate>
                                                                    <table width="550px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 250px;">
                                                                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblGrpData" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM") %>'></asp:Label>
                                                                            </td>
                                                                            <td style="width: 250px;">
                                                                                <asp:Label ID="lblGrpNameData" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblGrpNum" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvGrpNum" runat="server" ControlToValidate="rcbGroups"
                                                                ErrorMessage="Please select Group" ForeColor="Red" ValidationGroup="vgViewRule"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGroups" Text='<%# Eval("GROUPS.GRP_NUM") %>' runat="server" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter GROUPS.NAME column" HeaderText="Group Name"
                                                        UniqueName="GrpName" DataField="GROUPS.NAME" SortExpression="GROUPS.NAME" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditGrpName" runat="server" SkinID="NoBold" TabIndex="3"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%#Eval("GROUPS.NAME")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" Wrap="false" />
                                                        <ItemStyle VerticalAlign="Top" Width="200px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="ViewRuleDeleteColumn" ConfirmText="Are you sure you want to delete?">
                                                        <HeaderStyle HorizontalAlign="Center" Width="20px" />
                                                        <ItemStyle HorizontalAlign="Center" Width="20px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="ViewRuleEditColumn">
                                                    </EditColumn>
                                                </EditFormSettings>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsViewRule" runat="server" DefaultContainerName="TreatiesEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="VIEW_RULES" Include="GROUPS">
                                            <WhereParameters>
                                                <asp:ControlParameter ControlID="rgOrgRoles" DbType="Int32" Name="RLE_ID" PropertyName="SelectedValue" />
                                            </WhereParameters>
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgOrgRoles" DbType="Int32" Name="RLE_ID" PropertyName="SelectedValue" />
                                            </InsertParameters>
                                        </asp:EntityDataSource>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                                <asp:EntityDataSource ID="edsUserRole" runat="server" DefaultContainerName="TreatiesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="USER_ROLES" EntityTypeFilter="" Include="ORGANIZATION_USERS" OnInserting="edsUserRole_CUDFunction"
                                    OrderBy="it.ORGANIZATION_USERS.USERNAME" OnUpdating="edsUserRole_CUDFunction">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="rgOrgRoles" DbType="Int32" Name="RLE_ID" PropertyName="SelectedValue" />
                                    </WhereParameters>
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgOrgRoles" DbType="Int32" Name="RLE_ID" PropertyName="SelectedValue" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsOrgUsers" runat="server" DefaultContainerName="TreatiesEntities"
                                    EnableFlattening="False" EntitySetName="ORGANIZATION_USERS" EnableInsert="True"
                                    EnableUpdate="True" EnableDelete="True" OrderBy="it.USERNAME">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsGroups" runat="server" DefaultContainerName="TreatiesEntities"
                                    EnableFlattening="False" EntitySetName="GROUPS" EnableInsert="True" EnableUpdate="True"
                                    EnableDelete="True" OrderBy="it.GRP_NUM">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
