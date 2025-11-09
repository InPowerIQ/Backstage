<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UAndCRateSources.aspx.vb"
    Inherits="Admin_UAndCRateSources" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmUcRateSources" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUcRateSources" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUcRateSources" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampUcRateSources" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUcRateSources">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUcRateSources" LoadingPanelID="ralpUcRateSources" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUcRateSources" runat="server">
            <script language="javascript" type="text/javascript">

                var browserWinHeight;
                var UCRateIndex;
                var AllowRowSelect = "Y";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgUCRateSources_OnGridCreated(sender, args) {
                    var otherCtrlHt = 450;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgUCRateSources").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgUCRateSources").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgUcsModules_OnGridCreated(sender, args) {
                    var otherCtrlHt = 450;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgUcsModules").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgUcsModules").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function imgAddRecord_OnClientClick(sender) {
                    if (($find("<%= rgUcsModules.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUcsModules.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function imgModAddRecord_OnClientClick(sender) {
                    if ($find("<%= rgUCRateSources.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add the U and C Rate Source before adding the Module.");
                        return false;
                    }
                    else if (($find("<%= rgUCRateSources.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUCRateSources.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function rgUCRateSources_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        UCRateIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgUCRateSources_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (($find("<%=rgUcsModules.ClientID %>").get_editItems().length > 0) || ($find("<%=rgUcsModules.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel the changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[UCRateIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgUCRateSources_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgUcsModules.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUcsModules.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgUcRateSources")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgUcsModules_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgUCRateSources.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgUCRateSources.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgUcsModules")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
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
        <table id="tblUcRateSources" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUCRateSources" runat="server" Width="90%" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowAutomaticDeletes="true" AllowFilteringByColumn="false"
                        DataSourceID="edsUCRateSources" GridLines="None" AutoGenerateColumns="false"
                        AllowSorting="true">
                        <ValidationSettings ValidationGroup="vgUcRateSources" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgUCRateSources_OnGridCreated" OnCommand="rgUCRateSources_OnCommand"
                                OnRowClick="rgUCRateSources_OnRowClick" OnRowSelecting="rgUCRateSources_OnRowSelecting" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="UCS_ID" DataSourceID="edsUCRateSources"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    No records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemSettings AddNewRecordText="Add U and C Rate Source" />
                            <CommandItemTemplate>
                                <table id="tblUanCRateSrc" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return imgAddRecord_OnClientClick(this);" CommandName="InitInsert"
                                                ToolTip="Add U and C Rate Source" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add U and C Rate Source" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkUAndCClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkUAndCShowFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn UniqueName="UcsEditCommandColumn" ButtonType="ImageButton"
                                    InsertText="Save">
                                    <HeaderStyle VerticalAlign="Top" Width="50px" HorizontalAlign="Center"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px">
                                    </ItemStyle>
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="UCS_CODE" FilterControlAltText="Filter UCS_CODE column"
                                    SortExpression="UCS_CODE" HeaderText="Code" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                    UniqueName="UCS_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUcsCode" runat="server" Text='<%# Bind("UCS_CODE") %>'
                                            Width="80%" Style="text-transform: uppercase" MaxLength="10" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandUcsCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvUcsCode" runat="server" ControlToValidate="rtbUcsCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgUcRateSources">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUcsCode" runat="server" Text='<%# Eval("UCS_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUcsDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" Style="text-transform: uppercase" MaxLength="60" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvUcsDescription" runat="server" ControlToValidate="rtbUcsDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgUcRateSources">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUcsDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_MODIFICATIONS" FilterControlAltText="Filter ALLOW_MODIFICATIONS column"
                                    DataType="System.String" HeaderText="Allow Modifications?" AutoPostBackOnFilter="true"
                                    SortExpression="ALLOW_MODIFICATIONS" UniqueName="ALLOW_MODIFICATIONS">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAllowModification" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_MODIFICATIONS").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbAllowModification_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbAllowModification_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ALLOW_MODIFICATIONS", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ALLOW_MODIFICATIONS", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkAllowModification" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkAllowModification" runat="server" TabIndex="3" Checked='<%# IIF(Eval("ALLOW_MODIFICATIONS")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkAllowModification" runat="server" TabIndex="3" Checked='<%# IIF(Eval("ALLOW_MODIFICATIONS")="Y","True","False") %>'
                                            Enabled="false" SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="UCS_CODE"
                                    UniqueName="UcsDeleteColumn" ConfirmTextFormatString="Are you sure you want to delete the U and C Source Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px"></HeaderStyle>
                                    <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top"></ItemStyle>
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUcsModules" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowFilteringByColumn="false" AllowAutomaticUpdates="True" DataSourceID="edsUcsModules"
                        Width="90%" AllowSorting="true" GridLines="None">
                        <ValidationSettings ValidationGroup="vgUcsModules" />
                        <ClientSettings>
                            <ClientEvents OnCommand="rgUcsModules_OnCommand" OnGridCreated="rgUcsModules_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="UCM_ID,UCS_ID" DataSourceID="edsUcsModules"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Module" />
                            <CommandItemTemplate>
                                <table id="tblUanCMod" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return imgModAddRecord_OnClientClick(this);" CommandName="InitInsert"
                                                ToolTip="Add Module" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return imgModAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Module" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkModCClrFltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkModShowFltr" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    No records to display
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn UniqueName="UsModEditCommandColumn" ButtonType="ImageButton"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px">
                                    </ItemStyle>
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="U_C_MODULE" FilterControlAltText="Filter U_C_MODULE column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" HeaderText="Module Code"
                                    SortExpression="U_C_MODULE" UniqueName="U_C_MODULE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUCModule" runat="server" Text='<%# Bind("U_C_MODULE") %>'
                                            Width="80%" TabIndex="1" MaxLength="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandModCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvModuleCode" runat="server" ControlToValidate="rtbUCModule"
                                            Display="Dynamic" ErrorMessage="Please enter Module Code" ForeColor="Red" ValidationGroup="vgUcsModules">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUCModule" runat="server" Text='<%# Eval("U_C_MODULE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="90%" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUcModDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" TabIndex="2" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandModDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvModuleDesc" runat="server" ControlToValidate="rtbUcModDesc"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgUcsModules"
                                            Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUcModDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="260px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CURRENT_VERSION" FilterControlAltText="Filter CURRENT_VERSION column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" HeaderText="Current Version"
                                    SortExpression="CURRENT_VERSION" UniqueName="CURRENT_VERSION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbUcModCurVersn" runat="server" MaxLength="20" TabIndex="3"
                                            Width="90%" Text='<%# Bind("CURRENT_VERSION") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUcModCurrVersn" runat="server" Text='<%# Eval("CURRENT_VERSION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="U_C_MODULE"
                                    UniqueName="UcsModDeleteColumn" ConfirmTextFormatString="Are you sure you want to delete the Module Code - {0}?">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px"></HeaderStyle>
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsUcsModules" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.U_C_MODULE" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="U_C_MODULES">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgUCRateSources" Name="UCS_ID" PropertyName="SelectedValue"
                                DbType="Int32" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsUCRateSources" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.UCS_CODE" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="U_C_SOURCES">
                        <InsertParameters>
                            <asp:Parameter Name="ALLOW_MODIFICATIONS" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ALLOW_MODIFICATIONS" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
