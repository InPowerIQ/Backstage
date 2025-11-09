<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AlternateKeys.aspx.vb" Inherits="Admin_Alternate_Keys" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmAlternateKey" runat="server">
    <telerik:RadScriptManager ID="rsmAlternateKey" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpAlternatekey" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAlternatekeys" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAltkeys">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAltkeys" LoadingPanelID="ralpAlternatekey" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAltKeys" runat="server">
            <script type="text/javascript">
                var AllowRowSelect = "Y";
                var SelectedIndex
                var AltkeySelectIndex
                var AltKeySelectRow = "Y"
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgAlternatekey_OnCommand(sender, args) {

                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfKeyValueEdit.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgAltkeys")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }

                }
                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgObjectType") {
                        if (120 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }

                        if ($find("<%= rgObjectType.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgObjectType.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgAlternatekey") {
                        if (120 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }
                        if ($find("<%= rgAlternatekey.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgAlternatekey.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgKeyvalues") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (110 * 0.67) + "px";
                        }
                        if ($find("<%= rgKeyvalues.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgKeyvalues.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function rgObjectInsert_OnClientClick(sender, args) {
                    if ((document.getElementById("<%= hfObjEditValue.clientID %>").value == "YES") || (document.getElementById("<%= hfKeyValueEdit.clientID %>").value == "YES")) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }

                }
                function rgObjectType_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if ((document.getElementById("<%= hfObjEditValue.clientID %>").value == "YES") || (document.getElementById("<%= hfKeyValueEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgObjectType")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgObjectType_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }

                }
                function rgObjectType_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if ((document.getElementById("<%= hfObjEditValue.ClientID %>").value == "YES") || (document.getElementById("<%= hfKeyValueEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgAlternatekey_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        AltkeySelectIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }
                function rgAlternatekey_OnRowSelecting(sender, args) {
                    if (AltKeySelectRow == "Y") {
                        if (document.getElementById("<%= hfKeyValueEdit.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AltKeySelectRow = "N";
                            sender.get_masterTableView().get_dataItems()[AltkeySelectIndex].set_selected(true);
                            AltKeySelectRow = "Y"
                        }
                    }
                }

                function AltKeyInsert_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfKeyValueEdit.clientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                    if ($find("<%= rgObjectType.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Object Type before adding Alternate Key.");
                        return false;
                    }

                }

                function KeyValuesInsert_OnClientClick(sender, args) {
                    if ($find("<%= rgAlternatekey.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Alternate key before adding Key Value.");
                        return false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAltkeys" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgObjectType" runat="server" DataSourceID="edsObjectType" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="75%" AllowFilteringByColumn="false"
                        AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="False" />
                        <ValidationSettings ValidationGroup="vgObjectType" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgObjectType_OnCommand" OnRowSelecting="rgObjectType_OnRowSelecting"
                                OnRowClick="rgObjectType_OnRowClick" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="OBJ_TYP_ID"
                            DataSourceID="edsObjectType" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Object Type" />
                            <CommandItemTemplate>
                                <table id="tblObjCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Object Type" CommandName="InitInsert" OnClientClick="return rgObjectInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return rgObjectInsert_OnClientClick(this);"
                                                CommandName="InitInsert" ToolTip="Add Object Type" Text="Add Object Type" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="70px">
                                            <asp:LinkButton ID="lnkObjTypClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkObjTypShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="OBJ_TYP_CODE" FilterControlAltText="Filter OBJ_TYP_CODE column"
                                    HeaderText="Object Type" SortExpression="OBJ_TYP_CODE" UniqueName="OBJ_TYP_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbObjectType" runat="server" Text='<%# Bind("OBJ_TYP_CODE") %>'
                                            TabIndex="1" MaxLength="10" Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblObjTypeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvObjectType" runat="server" ErrorMessage="Please enter Object Type"
                                            ForeColor="Red" ValidationGroup="vgObjectType" ControlToValidate="rtbObjectType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblObjectType" runat="server" Text='<%# Eval("OBJ_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbObjectDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" MaxLength="60" Width="95%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblObjDescImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvObjDesc" runat="server" ControlToValidate="rtbObjectDesc"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgObjectType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblObjectDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="54%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="54%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="OBJ_TYP_CODE" ConfirmTextFormatString="Are you sure want to delete the Object Type - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsObjectType" runat="server" ConnectionString="name=GeneralEntities"
                        DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="OBJECT_TYPES" OrderBy="it.OBJ_TYP_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgAlternatekey" runat="server" CellSpacing="0" DataSourceID="edsAltkeys"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="75%" AllowSorting="True" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgAltkeys" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnCommand="rgAlternatekey_OnCommand" OnGridCreated="GridCreated" OnRowClick="rgAlternatekey_OnRowClick"
                                OnRowSelecting="rgAlternatekey_OnRowSelecting" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="OBJ_CLS_ID"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Alternate Key" />
                            <CommandItemTemplate>
                                <table id="tblAltKeyCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Alternate Key" CommandName="InitInsert" OnClientClick="return AltKeyInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return AltKeyInsert_OnClientClick(this);"
                                                CommandName="InitInsert" ToolTip="Add Alternate Key" Text="Add Alternate Key"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="70px">
                                            <asp:LinkButton ID="lnkAltKeyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkAltKeyShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="8%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="90%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' MaxLength="60"
                                            TabIndex="1" Width="95%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAltkeyName" runat="server" ControlToValidate="rtbName"
                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgAltkeys"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="64%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="64%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REQUIRED" FilterControlAltText="Filter REQUIRED column"
                                    HeaderText="Required?" SortExpression="REQUIRED" UniqueName="REQUIRED" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbRequired" runat="server" Checked='<%# IIF(Eval("REQUIRED")="Y","True","False") %>'
                                            TabIndex="2" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbRequired" runat="server" Checked="true" TabIndex="2" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRequired" runat="server" Checked='<%# IIF(Eval("REQUIRED")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="UNIQUE_PER_OBJECT" FilterControlAltText="Filter UNIQUE_PER_OBJECT column"
                                    HeaderText="Unique?" SortExpression="UNIQUE_PER_OBJECT" UniqueName="UNIQUE_PER_OBJECT"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbUnique" runat="server" Checked='<%# IIF(Eval("UNIQUE_PER_OBJECT")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbUnique" runat="server" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbUnique" runat="server" Checked='<%# IIF(Eval("UNIQUE_PER_OBJECT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="NAME" ConfirmTextFormatString="Are you sure want to delete the Alt Key - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAltkeys" runat="server" EnableDelete="True" EnableFlattening="False"
                        ConnectionString="name=GeneralEntities" DefaultContainerName="GeneralEntities"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="OBJECT_CLASSIFICATIONS"
                        OrderBy="it.NAME" Include="OBJECT_CLASS_VALUES,OBJECT_TYPES">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgObjectType" Name="OBJ_TYP_ID" DbType="Int32" PropertyName="selectedValue" />
                            <asp:Parameter Name="REQUIRED" DbType="String" />
                            <asp:Parameter Name="UNIQUE_PER_OBJECT" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="REQUIRED" DbType="String" />
                            <asp:Parameter Name="UNIQUE_PER_OBJECT" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgKeyvalues" runat="server" CellSpacing="0" DataSourceID="edsKeyvalue"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="75%" AllowSorting="True" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgKeyvalue" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="OBJ_VAL_ID" DataSourceID="edsKeyvalue"
                            CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Key value" />
                            <CommandItemTemplate>
                                <table id="tblKeyValueCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Key value" CommandName="InitInsert" OnClientClick="return KeyValuesInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return KeyValuesInsert_OnClientClick(this);"
                                                CommandName="InitInsert" ToolTip="Add Key value" Text="Add Key value" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 70px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkKeyValueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkKeyValueShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="OBJ_CLS_VALUE" FilterControlAltText="Filter OBJ_CLS_VALUE column"
                                    HeaderText="Value" SortExpression="OBJ_CLS_VALUE" UniqueName="OBJ_CLS_VALUE"
                                    FilterControlWidth="62%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbKeyvalue" runat="server" Text='<%# Bind("OBJ_CLS_VALUE") %>'
                                            TabIndex="1" Width="65%" MaxLength="60" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblKeyImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvKeyvalue" runat="server" ControlToValidate="rtbKeyvalue"
                                            ErrorMessage="Please enter Key Value" ForeColor="Red" ValidationGroup="vgKeyvalue"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblKeyvalue" runat="server" Text='<%# Eval("OBJ_CLS_VALUE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Font-Strikeout="False" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="OBJ_CLS_VALUE" ConfirmTextFormatString="Are you sure want to delete the Key value - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsKeyvalue" runat="server" ConnectionString="name=GeneralEntities"
                        DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="OBJECT_CLASS_VALUES" OrderBy="it.OBJ_CLS_VALUE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgAlternatekey" Name="OBJ_CLS_ID" DbType="Int32"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfObjEditValue" runat="server" />
                    <asp:HiddenField ID="hfKeyValueEdit" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
