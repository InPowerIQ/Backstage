<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalDynamicQuery.aspx.vb"
    Inherits="Admin_PortalDynamicQuery" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <div>
        <form id="fmPorDynQry" runat="server">
        <telerik:RadScriptManager ID="rsmPortalQuery" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalHdrs" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPortalHdrs" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPortHdrs">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPortHdrs" LoadingPanelID="ralpPortalHdrs" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortHdrs" runat="server">
            <script language="javascript" type="text/javascript">

                var AllowRowSelect = "Y";
                var SelectedIndex;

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

                function rgPortHdrs_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (125 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "125px";
                    }
                    if ($find("<%= rgPortHdrs.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgPortHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPortHdrs_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgPortHdrs_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_editItems().length > 0) || ($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel the Portal Details Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function AddNewRecordButton_OnClientClick(sender, args) {
                    if (($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_editItems().length > 0) || ($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Portal Details Changes");
                        return false;
                    }
                }

                function rgPortHdrs_OnCommand(sender, args) {
                    if (args.get_commandName() == "InitInsert" || args.get_commandName() == "Edit") {
                        if (($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_editItems().length > 0) || ($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel the Portal Details Changes");
                            args.set_cancel(true);
                        }
                    }

                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgPortHdrs")) {
                            args.set_cancel(true);
                        }
                    }

                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }

                }

                function rgPortDetails_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%= rgPortHdrs.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgPortHdrs.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel Portal Header Changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgPortDetails")) {
                            args.set_cancel(true);
                        }
                    }

                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }

                }
                function rgPortDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (200 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (200 * 0.67) + "px";
                    }
                    if ($find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgPortDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                function lnkPortDetCmdItmTxt_OnClientClick(sender, args) {
                    if ($find("<%= rgPortHdrs.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add Portal Header before adding Portal Details");
                        return false;
                    }
                    else if (($find("<%= rgPortHdrs.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgPortHdrs.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel Portal Header Changes");
                        return false;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortHdrs" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortHdrs" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" DataSourceID="edsPortHdrs" AllowSorting="true" Width="70%"
                        AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgPortHdrs" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgPortHdrs_OnGridCreated" OnRowClick="rgPortHdrs_OnRowClick"
                                OnRowSelecting="rgPortHdrs_OnRowSelecting" OnCommand="rgPortHdrs_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_QRY_HDR_ID" DataSourceID="edsPortHdrs"
                            AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Portal Headers" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <CommandItemTemplate>
                                <table id="tblPortHdrs" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Portal Header" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkPortCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Portal Header"
                                                SkinID="NoBold" OnClientClick="return AddNewRecordButton_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPortClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPortFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn FilterControlAltText="Filter PortHdrEditColumn column"
                                    ButtonType="ImageButton" UniqueName="PortHdrEditColumn" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="QRY_SECTION_TITLE" FilterControlAltText="Filter QRY_SECTION_TITLE column"
                                    HeaderText="Title" SortExpression="QRY_SECTION_TITLE" UniqueName="QRY_SECTION_TITLE"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbTitle" runat="server" AutoPostBack="false" TabIndex="1"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Text='<%# Bind("QRY_SECTION_TITLE") %>'
                                            Width="80%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblErrTitle" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="rtbTitle"
                                            Display="Dynamic" ErrorMessage="Please enter Title" ForeColor="Red" ValidationGroup="vgPortHdrs"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTitle" runat="server" SkinID="NoBold" Text='<%# Eval("QRY_SECTION_TITLE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="40%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SOURCE_NAME" FilterControlAltText="Filter SOURCE_NAME column"
                                    HeaderText="Source Table/ View" SortExpression="SOURCE_NAME" UniqueName="SOURCE_NAME"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSource" runat="server" AutoPostBack="false" MaxLength="40"
                                            Text='<%# Bind("SOURCE_NAME") %>' Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblErrSource" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSource" runat="server" ControlToValidate="rtbSource"
                                            Display="Dynamic" ErrorMessage="Please enter Source Table/ View" ForeColor="Red"
                                            ValidationGroup="vgPortHdrs"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSource" runat="server" SkinID="NoBold" Text='<%# Eval("SOURCE_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="40%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn FilterControlAltText="Filter column column" UniqueName="DeletePortHdrcolumn"
                                    ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="QRY_SECTION_TITLE"
                                    ConfirmTextFormatString="Are you sure you want to delete the Title - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortDetails" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" DataSourceID="edsPortDetails" Width="90%" AllowFilteringByColumn="false"
                        AllowSorting="true">
                        <ValidationSettings ValidationGroup="vgPortDetails" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPortDetails_OnGridCreated" OnCommand="rgPortDetails_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_QRY_DET_ID" DataSourceID="edsPortDetails"
                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table id="tblFlxDet" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Portal Detail" CommandName="InitInsert" OnClientClick="return lnkPortDetCmdItmTxt_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkPortDetCmdItmTxt" CommandName="InitInsert" runat="server"
                                                Text="Add Portal Details" SkinID="NoBold" OnClientClick="return lnkPortDetCmdItmTxt_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPortDetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPortDetFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn FilterControlAltText="Filter PortDetEditColumn column"
                                    UniqueName="PortDetEditColumn" InsertText="Save" UpdateText="Update" ButtonType="ImageButton">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="COLUMN_NAME" FilterControlAltText="Filter COLUMN_NAME column"
                                    HeaderText="Column Name" SortExpression="COLUMN_NAME" UniqueName="COLUMN_NAME"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbColName" runat="server" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false" MaxLength="40"
                                            Text='<%# Bind("COLUMN_NAME") %>' Width="80%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblErrColName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvColName" runat="server" ControlToValidate="rtbColName"
                                            Display="Dynamic" ErrorMessage="Please enter Column Name" ForeColor="Red" ValidationGroup="vgPortDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblColName" runat="server" SkinID="NoBold" Text='<%# Eval("COLUMN_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="30%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_NAME" FilterControlAltText="Filter DISPLAY_NAME column"
                                    HeaderText="Display Name" SortExpression="DISPLAY_NAME" UniqueName="DISPLAY_NAME"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDisplayName" runat="server" AutoPostBack="false" MaxLength="60"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" Text='<%# Bind("DISPLAY_NAME") %>'
                                            TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblErrDisName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDisplayName" runat="server" ControlToValidate="rtbDisplayName"
                                            ErrorMessage="Please enter Display Name" Display="Dynamic" ForeColor="Red" ValidationGroup="vgPortDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisplayName" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="40%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATA_TYPE" FilterControlAltText="Filter DATA_TYPE column"
                                    HeaderText="Data Type" SortExpression="DATA_TYPE" UniqueName="DATA_TYPE" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDispName" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false" Text='<%# Bind("DATA_TYPE") %>'
                                            Width="80%" TabIndex="3">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblErrDataType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDataType" runat="server" ControlToValidate="rtbDispName"
                                            Display="Dynamic" ValidationGroup="vgPortDetails" ForeColor="Red" ErrorMessage="Please enter </br> Data Type"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDataType" runat="server" SkinID="NoBold" Text='<%# Eval("DATA_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" FilterControlAltText="Filter DISPLAY_ORDER column"
                                    HeaderText="Display Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDisOrder" runat="server" Width="50%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false" MaxLength="4"
                                            Text='<%# Bind("DISPLAY_ORDER") %>' TabIndex="4">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisOrder" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_ORDER") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                    UniqueName="PortDetDeleteColumn" ConfirmTextFields="COLUMN_NAME" ConfirmTextFormatString="Are you sure you want to delete the Column Name - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsPortDetails" runat="server" DefaultContainerName="AdminPortalEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="PORTAL_QRY_DETAILS" Include="PORTAL_QRY_HDRS" OrderBy="it.DISPLAY_ORDER">
            <InsertParameters>
                <asp:ControlParameter ControlID="rgPortHdrs" DbType="Int32" Name="PORT_QRY_HDR_ID"
                    PropertyName="SelectedValue" />
            </InsertParameters>
        </asp:EntityDataSource>
        <asp:EntityDataSource ID="edsPortHdrs" runat="server" DefaultContainerName="AdminPortalEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="PORTAL_QRY_HDRS" OrderBy="it.QRY_SECTION_TITLE">
        </asp:EntityDataSource>
        </form>
    </div>
</body>
</html>
