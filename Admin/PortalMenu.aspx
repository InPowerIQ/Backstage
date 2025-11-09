<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalMenu.aspx.vb" Inherits="Admin_PortalMenu" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPortalMenu" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPortalMenu" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalMenu" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPortalMenu" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMenu">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMenu" LoadingPanelID="ralpPortalMenu" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortalMenu" runat="server">
            <script language="javascript" type="text/javascript">

                var AllowRowSelect = "Y";
                var PortMenuIndex;
                var browserWinHeight;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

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

                function GridCreated(sender, args) {
                    var otherCtrlHt = 490;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgMasterMenu") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }

                    if (sender.get_id() == "rgMenuAccess") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }

                    if (sender.get_id() == "rgAdminServices") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    GridCreated($find("<%= rgMasterMenu.ClientID %>"), '');
                    GridCreated($find("<%= rgMenuAccess.ClientID %>"), '');
                    GridCreated($find("<%= rgAdminServices.ClientID %>"), '');
                }

                function rgMasterMenu_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("ValidateMenu")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }

                    else if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgMenuAccess.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgMenuAccess.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (($find("<%= rgAdminServices.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminServices.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbMenus_OnClientSelectIndexChanging(sender, args) {
                    var menuDesc = args.get_item().get_text();
                    var rtbBsMenuName = document.getElementById(sender.get_id().replace("rcbMenus", "rtbBsMenuName"));
                    if (rtbBsMenuName.value.toUpperCase() == menuDesc) {
                        alert(menuDesc + " - can not be a parent to itself");
                        sender.clearSelection();
                        args.set_cancel(true);
                    }
                }

                function rcbRole_OnClientSelectIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var lblItemRoleDesc = $telerik.findElement(args.get_item().get_element(), "lblItemRoleDesc").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbRole", "lblRoleEdit")).innerHTML = lblItemRoleDesc;
                    }
                }

                function rcbRole_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbRole", "lblRoleEdit")).innerHTML = "";
                    }
                }

                function rcbAdminServ_OnClientSelectIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var lblItemSrvDesc = $telerik.findElement(args.get_item().get_element(), "lblItemSrvDesc").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbAdminServ", "lblAdminSrvDescEdit")).innerHTML = lblItemSrvDesc;
                    }
                }

                function rcbAdminServ_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbAdminServ", "lblAdminSrvDescEdit")).innerHTML = "";
                    }
                }

                function imgAddMenu_onClientClick(sender) {
                    if (($find("<%= rgMenuAccess.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgMenuAccess.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (($find("<%= rgAdminServices.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminServices.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function imgAddMenuAccess_onClientClick(sender) {
                    if ($find('<%= rgMasterMenu.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Menu before adding Role");
                        return false;
                    }

                    if (($find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgMasterMenu.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (($find("<%= rgAdminServices.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgAdminServices.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function imgAddAdminServ_onClientClick(sender) {
                    if ($find('<%= rgMasterMenu.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Menu before adding Administrative Service");
                        return false;
                    }

                    if (($find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgMasterMenu.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (($find("<%= rgMenuAccess.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgMenuAccess.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function rgMasterMenu_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        PortMenuIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgMasterMenu_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (($find("<%=rgMenuAccess.ClientID %>").get_editItems().length > 0) || ($find("<%=rgMenuAccess.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel the changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[PortMenuIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                        else if (($find("<%=rgAdminServices.ClientID %>").get_editItems().length > 0) || ($find("<%=rgAdminServices.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel the changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[PortMenuIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblMenu" runat="server" style="table-layout: fixed; width: 100%">
            <tr>
                <td colspan="2">
                    <table id="tblmenuName" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgMasterMenu" runat="server" DataSourceID="edsMenu" AllowAutomaticDeletes="True"
                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                                    GroupPanelPosition="Top" Width="100%" ResolvedRenderMode="Classic" AllowFilteringByColumn="false">
                                    <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="GridCreated" OnCommand="rgMasterMenu_OnCommand" OnRowClick="rgMasterMenu_OnRowClick"
                                            OnRowSelecting="rgMasterMenu_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" FrozenColumnsCount="3" SaveScrollPosition="true" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_MENU_ID" DataSourceID="edsMenu"
                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="Add Portal Menu" />
                                        <CommandItemTemplate>
                                            <table id="tblMenuDetails" runat="server" width="100%">
                                                <tr>
                                                    <td runat="server" style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Portal Menu" OnClientClick="return imgAddMenu_onClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgAddMenu_onClientClick(this);"
                                                            CommandName="InitInsert" Text="Add Portal Menu"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkAdmPortMenuClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkAdmPortalMenuShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                            <telerik:GridEditCommandColumn UniqueName="MenuEditCommandColumn" ButtonType="ImageButton"
                                                InsertText="Save">
                                                <HeaderStyle VerticalAlign="Top" Width="50px" Wrap="False" HorizontalAlign="Center" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px">
                                                </ItemStyle>
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="DISP_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISP_SEQ column"
                                                HeaderText="Seq" SortExpression="DISP_SEQ" UniqueName="DISP_SEQ" FilterControlWidth="60%"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDispSeq" runat="server" Text='<%# Bind("DISP_SEQ") %>'
                                                        TabIndex="1" MaxLength="5" Width="80%" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvDispSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ControlToValidate="rntbDispSeq"
                                                        ErrorMessage="Please enter Seq" ForeColor="Red" ValidationGroup="ValidateMenu"
                                                        Display="Dynamic">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDispSeq" runat="server" Text='<%# Eval("DISP_SEQ") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="MENU_NAME" FilterControlAltText="Filter MENU_NAME column"
                                                HeaderText="Menu Name" SortExpression="MENU_NAME" UniqueName="MENU_NAME" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbBsMenuName" runat="server" Text='<%# Bind("MENU_NAME") %>'
                                                        TabIndex="2" MaxLength="40" Width="90%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImptMenuName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvBsMenuName" runat="server" ControlToValidate="rtbBsMenuName"
                                                        ErrorMessage="Please enter Menu Name" ForeColor="Red" ValidationGroup="ValidateMenu"
                                                        Display="Dynamic">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBsMenuName" runat="server" Text='<%# Eval("MENU_NAME") %>' SkinID="NoBold">
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="320px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="320px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbBsDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        TabIndex="3" MaxLength="60" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImptDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvBsDescription" runat="server" ControlToValidate="rtbBsDescription"
                                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValidateMenu"
                                                        Display="Dynamic">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBsDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="420px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="420px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PORTAL_MENU2.menu_name" SortExpression="PORTAL_MENU2.menu_name"
                                                DataType="System.String" UniqueName="PORTAL_MENU2.menu_name" HeaderText="Parent"
                                                FilterControlAltText="Filter PORTAL_MENU2.menu_name column" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblParentMenu" runat="server" SkinID="NoBold" Text='<%#Eval("PORTAL_MENU2.menu_name")%>'></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbMenus" runat="server" DataSourceID="edsParentMenu" DataValueField="PORT_MENU_ID"
                                                        DataTextField="MENU_NAME" SelectedValue='<%# Bind("PARENT_PORT_MENU_ID") %>'
                                                        TabIndex="4" EnableLoadOnDemand="true" DropDownWidth="500px" OnClientKeyPressing="OnClientKeyPressing"
                                                        MarkFirstMatch="true" AppendDataBoundItems="true" Width="95%" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" EmptyMessage="select"
                                                        OnClientSelectedIndexChanging="rcbMenus_OnClientSelectIndexChanging">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" width="220px">
                                                                        <asp:Label ID="lblHdrMenu" runat="server" Text="Menu Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" width="220px">
                                                                        <asp:Label ID="lblMenuName" runat="server" Text='<%# Eval("MENU_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="250px"
                                                    Wrap="False"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top" Font-Bold="False" HorizontalAlign="Left" Width="250px"
                                                    Wrap="False"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="MENU_ACTION" FilterControlAltText="Filter MENU_ACTION column"
                                                HeaderText="Action" SortExpression="MENU_ACTION" UniqueName="MENU_ACTION" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbBsMenuAction" runat="server" Text='<%# Bind("MENU_ACTION") %>'
                                                        MaxLength="128" Width="95%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="5">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBsMenuAction" runat="server" Text='<%# Eval("MENU_ACTION") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="270px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="270px" Wrap="False" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Show Student Dropdown?" DataField="SPORTS_CONTEXT_FLAG"
                                                SortExpression="SPORTS_CONTEXT_FLAG" AutoPostBackOnFilter="true" UniqueName="SPORTS_CONTEXT_FLAG"
                                                FilterControlAltText="Filter SPORTS_CONTEXT_FLAG column">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbSportsContext" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SPORTS_CONTEXT_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbSportsContext_SelectedIndexChanged" Width="80%"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbSportsContextFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbSportsContext_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("SPORTS_CONTEXT_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("SPORTS_CONTEXT_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSports" runat="server" Enabled="false" Checked='<%# IIF(Eval("SPORTS_CONTEXT_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbSportsEdit" runat="server" TabIndex="6" Checked='<%# IIF(Eval("SPORTS_CONTEXT_FLAG")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbSportsEdit" runat="server" TabIndex="6" />
                                                </InsertItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px">
                                                </HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Show Menu on Left?" DataField="SHOW_MENU_IN_PORTAL"
                                                SortExpression="SHOW_MENU_IN_PORTAL" AutoPostBackOnFilter="true" UniqueName="SHOW_MENU_IN_PORTAL"
                                                FilterControlAltText="Filter SHOW_MENU_IN_PORTAL column">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbShowMenuonLeft" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_MENU_IN_PORTAL").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbShowMenuonLeft_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbShowMenuonLeft" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbShowMenuonLeft_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("SHOW_MENU_IN_PORTAL", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("SHOW_MENU_IN_PORTAL", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbMenu" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_MENU_IN_PORTAL")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbMenuEdit" runat="server" TabIndex="7" Checked='<%# IIF(Eval("SHOW_MENU_IN_PORTAL")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbMenuEdit" runat="server" Checked="true" TabIndex="7" />
                                                </InsertItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px">
                                                </HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Show Employee Dropdown?" DataField="EMPLOYEE_CONTEXT_FLAG"
                                                SortExpression="EMPLOYEE_CONTEXT_FLAG" AutoPostBackOnFilter="true" UniqueName="EMPLOYEE_CONTEXT_FLAG"
                                                FilterControlAltText="Filter EMPLOYEE_CONTEXT_FLAG column">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbShowEmployee" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTEXT_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbShowEmployee_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbShowEmployee" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbShowEmployee_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("EMPLOYEE_CONTEXT_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("EMPLOYEE_CONTEXT_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbEmployee" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYEE_CONTEXT_FLAG")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbEmployeeEdit" runat="server" TabIndex="8" Checked='<%# IIF(Eval("EMPLOYEE_CONTEXT_FLAG")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbEmployeeEdit" runat="server" TabIndex="8" />
                                                </InsertItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px">
                                                </HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Show to Termed Emp?" DataField="SHOW_TERM_EMP"
                                                SortExpression="SHOW_TERM_EMP" AutoPostBackOnFilter="true" UniqueName="SHOW_TERM_EMP"
                                                FilterControlAltText="Filter SHOW_TERM_EMP column">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbShowTermedEmp" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_TERM_EMP").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbShowTermedEmp_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbShowTermedEmp" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbShowTermedEmp_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("SHOW_TERM_EMP", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("SHOW_TERM_EMP", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbTermEmp" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_TERM_EMP")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbTermEdit" runat="server" TabIndex="9" Checked='<%# IIF(Eval("SHOW_TERM_EMP")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbTermEdit" runat="server" TabIndex="9" />
                                                </InsertItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px">
                                                </HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn  HeaderText="Show Report sel Button?" DataField="SHOW_RPT_TYP_SEL_OPT_FLAG" 
                                                SortExpression="SHOW_RPT_TYP_SEL_OPT_FLAG" UniqueName="SHOW_RPT_TYP_SEL_OPT_FLAG" FilterControlAltText="Filter SHOW_RPT_TYP_SEL_OPT_FLAG column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbShowRptTypSelOptFlag" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SHOW_RPT_TYP_SEL_OPT_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbShowRptTypSelOptFlag_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbShowRptTypSelOptFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbShowRptTypSelOptFlag_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("SHOW_RPT_TYP_SEL_OPT_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("SHOW_RPT_TYP_SEL_OPT_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbShowRptTypSelOptFlag" runat="server" Checked='<%# IIf(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG") = "Y", "True", "False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbShowRptTypSelOptFlag" runat="server" TabIndex="10" Checked='<%# IIf(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG") = "Y", "True", "False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbShowRptTypSelOptFlag" runat="server" TabIndex="10" />
                                                </InsertItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn> 
                                             <telerik:GridTemplateColumn  HeaderText="Default to Trdx?" DataField="DEFAULT_TO_TRDX" 
                                                SortExpression="DEFAULT_TO_TRDX" UniqueName="DEFAULT_TO_TRDX" FilterControlAltText="Filter DEFAULT_TO_TRDX column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%">
                                                  <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbDefaultToTrdx" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DEFAULT_TO_TRDX").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDefaultToTrdx_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDefaultToTrdx" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDefaultToTrdx_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DEFAULT_TO_TRDX", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DEFAULT_TO_TRDX", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultToTrdx" runat="server" Checked='<%# IIf(Eval("DEFAULT_TO_TRDX") = "Y", "True", "False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultToTrdx" runat="server" TabIndex="11" Checked='<%# IIf(Eval("DEFAULT_TO_TRDX") = "Y", "True", "False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbDefaultToTrdx" runat="server" TabIndex="11" />
                                                </InsertItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>                                                    
                                            <telerik:GridButtonColumn CommandName="Delete" ButtonType="ImageButton" UniqueName="MenuDeleteColumn"
                                                ConfirmTextFormatString="Are you sure you want to delete the Portal Menu - {0}?"
                                                ConfirmTextFields="MENU_NAME">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <asp:EntityDataSource ID="edsMenu" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PORTAL_MENU" Include="PORTAL_MENU2" OrderBy="it.DISP_SEQ">
                        <InsertParameters>
                            <asp:Parameter Name="SPORTS_CONTEXT_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_MENU_IN_PORTAL" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTEXT_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_TERM_EMP" DbType="String" />
                            <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                            <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="SPORTS_CONTEXT_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_MENU_IN_PORTAL" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTEXT_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_TERM_EMP" DbType="String" />
                            <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                            <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsParentMenu" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableFlattening="False" EntitySetName="PORTAL_MENU" OrderBy="it.MENU_NAME">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr align="left">
                <td valign="top" style="padding-right: 10px; padding-top: 10px; table-layout: fixed">
                    <asp:Label ID="lblLegRole" runat="server" Text="Roles"></asp:Label>
                    <telerik:RadGrid ID="rgMenuAccess" runat="server" CellSpacing="0" DataSourceID="edsRole"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" Width="100%"
                        AutoGenerateColumns="False" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgRoleAccess" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_ROLE_MENU_ID,PORT_MENU_ID"
                            AllowMultiColumnSorting="true" DataSourceID="edsRole" CommandItemDisplay="Top"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Role" />
                            <CommandItemTemplate>
                                <table id="tblAdminPortalTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Role" CommandName="InitInsert" OnClientClick="return imgAddMenuAccess_onClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Role"
                                                OnClientClick="return imgAddMenuAccess_onClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRoleClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRoleShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn UniqueName="RoleEditCommandColumn" ButtonType="ImageButton"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PORTAL_ROLES.PORT_ROLE" FilterControlAltText="Filter PORTAL_ROLES.PORT_ROLE column"
                                    HeaderText="Port Role" SortExpression="PORTAL_ROLES.PORT_ROLE" UniqueName="PORTAL_ROLES.PORT_ROLE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbRole" runat="server" DataSourceID="sdsRoles" DataTextField="port_role"
                                            DataValueField="port_role_id" Width="90%" SelectedValue='<%# Bind("PORT_ROLE_ID") %>'
                                            TabIndex="1" EmptyMessage="Select" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                            OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="420px" MarkFirstMatch="true"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                            OnClientSelectedIndexChanged="rcbRole_OnClientSelectIndexChanged" OnClientDropDownClosed="rcbRole_OnClientDropDownClosed">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" align="left" style="width: 125px;">
                                                            <asp:Label ID="lblHdrRole" runat="server" Text="Role"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrRoleDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 125px;">
                                                            <asp:Label ID="lblItemRole" runat="server" SkinID="NoBold" Text='<%# Eval("port_role") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblItemRoleDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvRole" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="rcbRole"
                                            ErrorMessage="Please select Port Role" ForeColor="Red" ValidationGroup="vgRoleAccess"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRole" runat="server" Text='<%# Eval("PORTAL_ROLES.PORT_ROLE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle VerticalAlign="Top" Width="10%" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Description" DataField="PORTAL_ROLES.DESCRIPTION"
                                    FilterControlAltText="Filter PORTAL_ROLES.DESCRIPTION column" UniqueName="PORTAL_ROLES.DESCRIPTION"
                                    SortExpression="PORTAL_ROLES.DESCRIPTION" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblRoleDesc" runat="server" Text='<%# Eval("PORTAL_ROLES.DESCRIPTION") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblRoleEdit" runat="server" SkinID="NoBold" Text='<%# Eval("PORTAL_ROLES.DESCRIPTION") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblRoleEdit" SkinID="NoBold" runat="server"></asp:Label>
                                    </InsertItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="15%">
                                    </HeaderStyle>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="RoleDeleteColumn"
                                    ConfirmTextFormatString="Are you sure you want to delete the Role - {0} ?" ConfirmTextFields="PORTAL_ROLES.PORT_ROLE">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="4%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="4%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsRole" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="PORTAL_MENU_ROLES"
                        Include="PORTAL_ROLES" OrderBy="it.PORTAL_ROLES.PORT_ROLE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgMasterMenu" DbType="Int32" Name="PORT_MENU_ID"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsRoles" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                            port_role_id
                                            , port_role
                                            , description
                                      FROM
                                            portal_roles 
                                      ORDER BY 
                                            port_role"></asp:SqlDataSource>
                </td>
                <td valign="top" style="padding-top: 10px">
                    <asp:Label ID="lblLegAdmin" runat="server" Text="Allowed Administrative Services"></asp:Label>
                    <telerik:RadGrid ID="rgAdminServices" runat="server" DataSourceID="edsAdminServices"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" Width="100%"
                        AutoGenerateColumns="False" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgAdminServices" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="MNU_ADM_SERV_ID,PORT_MENU_ID"
                            DataSourceID="edsAdminServices" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Service" />
                            <CommandItemTemplate>
                                <table id="tblAdminService" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Service" OnClientClick="return imgAddAdminServ_onClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Service"
                                                SkinID="NoBold" OnClientClick="return imgAddAdminServ_onClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkServiceCClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkServiceShowFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn UniqueName="AdminEditCommandColumn" ButtonType="ImageButton"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ADMIN_SERVICES.ADM_SERV_CODE" FilterControlAltText="Filter ADMIN_SERVICES.ADM_SERV_CODE column"
                                    HeaderText="Service" SortExpression="ADMIN_SERVICES.ADM_SERV_CODE" UniqueName="ADMIN_SERVICES.ADM_SERV_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAdminServ" runat="server" DataSourceID="sdsAdminServices"
                                            TabIndex="1" DataTextField="adm_serv_code" DataValueField="adm_serv_id" Width="90%"
                                            DropDownWidth="420px" SelectedValue='<%# Bind("ADM_SERV_ID") %>' EmptyMessage="Select"
                                            AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith"
                                            OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbAdminServ_OnClientSelectIndexChanged"
                                            OnClientDropDownClosed="rcbAdminServ_OnClientDropDownClosed">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" align="left" style="width: 125px;">
                                                            <asp:Label ID="lblHdrSrvCode" runat="server" Text="Service Code"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrSrvDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 125px;">
                                                            <asp:Label ID="lblItemSrvCode" runat="server" SkinID="NoBold" Text='<%# Eval("adm_serv_code") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblItemSrvDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvAdmServ" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAdminServ" runat="server" ControlToValidate="rcbAdminServ"
                                            ErrorMessage="Please select Service" ForeColor="Red" ValidationGroup="vgAdminServices"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminServ" runat="server" Text='<%# Eval("ADMIN_SERVICES.ADM_SERV_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Description" SortExpression="ADMIN_SERVICES.DESCRIPTION"
                                    DataField="ADMIN_SERVICES.DESCRIPTION" FilterControlAltText="Filter ADMIN_SERVICES.DESCRIPTION column"
                                    UniqueName="ADMIN_SERVICES.DESCRIPTION" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminSrvDesc" runat="server" Text='<%# Eval("ADMIN_SERVICES.DESCRIPTION") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblAdminSrvDescEdit" runat="server" SkinID="NoBold" Text='<%# Eval("ADMIN_SERVICES.DESCRIPTION") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblAdminSrvDescEdit" SkinID="NoBold" runat="server"></asp:Label>
                                    </InsertItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="15%">
                                    </HeaderStyle>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AdminDeleteColumn"
                                    ConfirmTextFormatString="Are you sure you want to delete the Service - {0}?"
                                    ConfirmTextFields="ADMIN_SERVICES.ADM_SERV_CODE">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="4%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="4%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAdminServices" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="MENU_ADMIN_SERVICES"
                        Include="ADMIN_SERVICES" OrderBy="it.ADMIN_SERVICES.ADM_SERV_CODE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgMasterMenu" DbType="Int32" Name="PORT_MENU_ID"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsAdminServices" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                             adm_serv_id
                                             , adm_serv_code
                                             , description
                                      FROM 
                                             admin_services 
                                      ORDER BY 
                                             adm_serv_code"></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
