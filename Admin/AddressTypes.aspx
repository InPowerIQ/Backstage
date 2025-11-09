<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AddressTypes.aspx.vb" Inherits="Admin_AddressTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAddressTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAddressTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAddressTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAddressTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgAddressTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgAddressTypes" LoadingPanelID="ralpAddressTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAddressTypes" runat="server">
            <script language="javascript" type="text/javascript">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgAddressTypes_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        // IE 6+ in 'standard compliant mode'
                        browserWinHeight = document.documentElement.clientHeight;
                    }

                    var otherCtrlHlt = 155;
                    var decideHt = browserWinHeight - otherCtrlHlt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgAddressTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgAddressTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgAddressTypes_OnGridCreated($find("<%= rgAddressTypes.ClientID%>"), ' ');
                }

                function rgAddressTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgAddressTypes")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }                   
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAddressTypes" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAddressTypes" runat="server" CellSpacing="0" DataSourceID="edsAddressTypes"
                        GridLines="None" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                        Width="700px" AllowFilteringByColumn="false" AllowSorting="True" >
                        <ValidationSettings ValidationGroup="vgAddressTypes" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgAddressTypes_OnGridCreated" OnCommand="rgAddressTypes_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ADD_TYPE_ID" DataSourceID="edsAddressTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true" >
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Address Type" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Address Type"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ADD_TYPE_CODE" FilterControlAltText="Filter ADD_TYPE_CODE column"
                                    HeaderText="Address Type" SortExpression="ADD_TYPE_CODE" UniqueName="ADD_TYPE_CODE"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddressType" runat="server" Text='<%# Bind("ADD_TYPE_CODE") %>' 
                                            TabIndex="1" Style="text-transform: uppercase" MaxLength="10" Width="65%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAddressType" runat="server" ControlToValidate="rtbAddressType"
                                            ErrorMessage="Please enter Address Type" ForeColor="Red" ValidationGroup="vgAddressTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddressType" runat="server" Text='<%# Eval("ADD_TYPE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REQUIRED" FilterControlAltText="Filter REQUIRED column"
                                    HeaderText="Required?" SortExpression="REQUIRED" UniqueName="REQUIRED" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbREQUIRED" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REQUIRED").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbREQUIRED_OnClientSelectedIndexChanged" Width="80px"
                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbRequired" runat="server">
                                            <script type="text/javascript">
                                                function rcbREQUIRED_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("REQUIRED", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("REQUIRED", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbRequired" runat="server" Checked='<%# IIF(Eval("REQUIRED")="Y","True","False") %>'
                                            TabIndex="2" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbRequired" Checked="true" runat="server" TabIndex="2" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRequired" runat="server" Checked='<%# IIF(Eval("REQUIRED")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" ConfirmTextFormatString="Are you sure you want to delete the Address Type - {0} ?"
                                    FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                    ConfirmTextFields="ADD_TYPE_CODE" CommandName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAddressTypes" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="ADDRESS_TYPES" OrderBy="it.ADD_TYPE_CODE ASC" OnInserting="edsAddressTypes_CUDFunction"
                        OnUpdating="edsAddressTypes_CUDFunction">
                        <InsertParameters>
                            <asp:Parameter Name="REQUIRED" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="REQUIRED" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
