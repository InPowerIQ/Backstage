<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Networks.aspx.vb" Inherits="Admin_Networks" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmNetworks" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNetworks" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNetworks" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramNetworks" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblNetworks">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblNetworks" LoadingPanelID="ralpNetworks" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbNetworks" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgNetworks_OnGridCreated(sender, args) {
                    var broseWinHeight = document.body.clientHeight;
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

                    var otherCtrlHt = 189;
                    var DecidedHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }
                    if ($find("<%= rgNetworks.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgNetworks.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightenedItem().get_text());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true)
                    }
                }

                function rgNetworks_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbNetworks.click();
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblNetworks" runat="server" width="90%">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbNetworks" runat="server" Text="Networks(F8)">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNetworks" runat="server" DataSourceID="edsNetworks" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" GridLines="None"
                        AllowFilteringByColumn="false" AllowSorting="True" Width="100%" OnKeyDown="rgNetworks_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="vgNetworks" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgNetworks_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="edsNetworks" AutoGenerateColumns="False" DataKeyNames="PTY_ID"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Network" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Network" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter NetworkEditColumn column"
                                    InsertText="Save" UpdateText="Update" UniqueName="NetworkEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                    HeaderText="Party Num" SortExpression="PTY_NUM" UniqueName="PTY_NUM" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPartyNum" runat="server" MaxLength="12" Resize="None"
                                            Style="text-transform: uppercase" Text='<%# Bind("PTY_NUM") %>' Width="70%" TabIndex="1"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvParty" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" ControlToValidate="rtbPartyNum"
                                            ErrorMessage="Please enter<br/> Party Num" ForeColor="Red" Display="Dynamic"
                                            ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="11%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                    HeaderText="Federal ID" SortExpression="FID_SSN" UniqueName="FID_SSN" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFederalId" runat="server" LabelWidth="64px" MaxLength="12"
                                            Style="text-transform: uppercase" Text='<%# Bind("FID_SSN") %>' Width="70%" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvFederalId" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFederalId" runat="server" ControlToValidate="rtbFederalId"
                                            ErrorMessage="Please enter <br/> Federal ID" ForeColor="Red" Display="Dynamic"
                                            ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFederalId" runat="server" SkinID="NoBold" Text='<%# Eval("FID_SSN") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="9%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" Text='<%# Bind("NAME") %>'
                                            Style="text-transform: uppercase" Width="90%" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ErrorMessage="Please enter Name" ForeColor="Red" Display="Dynamic" ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="18%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INTERFACE_PTY_NUM" FilterControlAltText="Filter INTERFACE_PTY_NUM column"
                                    HeaderText="Interface Pty Num" SortExpression="INTERFACE_PTY_NUM" UniqueName="INTERFACE_PTY_NUM"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbInterface" runat="server" Style="text-transform: uppercase"
                                            MaxLength="40" Text='<%# Bind("INTERFACE_PTY_NUM") %>' Width="90%" TabIndex="4"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvInterface" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvInterface" runat="server" ControlToValidate="rtbInterface"
                                            ErrorMessage="Please enter Interface <br/> Party Num" ForeColor="Red" Display="Dynamic"
                                            ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInterface" runat="server" SkinID="NoBold" Text='<%# Eval("INTERFACE_PTY_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12%"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WEB_NETWORK_SEARCH" FilterControlAltText="Filter WEB_NETWORK_SEARCH column"
                                    HeaderText="Web Search?" SortExpression="WEB_NETWORK_SEARCH" UniqueName="WEB_NETWORK_SEARCH"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                    FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbWebSearch" TabIndex="5" Width="50%" runat="server" Checked='<%# IF(Eval("WEB_NETWORK_SEARCH") Is DBNull.Value,"True",IIF(Eval("WEB_NETWORK_SEARCH")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbWebSearch" runat="server" Enabled="false" Checked='<%# IIF(Eval("WEB_NETWORK_SEARCH")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWebSearch" runat="server" Width="75px" SelectedValue='<%# TryCast(Container,GridItem).OwnertableView.GetColumn("WEB_NETWORK_SEARCH").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="false"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="PTY_NUM"
                                    ConfirmTextFormatString="Are you sure you want to delete this Party Num - {0}?"
                                    FilterControlAltText="Filter NetworkDeletecolumn column" UniqueName="NetworkDeletecolumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsNetworks" runat="server" DefaultContainerName="Entities"
            OnInserting="edsNetworks_CUDFunction" OnUpdating="edsNetworks_CUDFunction" EnableDelete="True"
            EnableFlattening="False" OrderBy="it.PTY_NUM" EnableInsert="True" EnableUpdate="True"
            EntitySetName="PARTIES" Include="party_usages,party_usages.party_types">
            <WhereParameters>
                <asp:Parameter Name="rgNetworks" DbType="Int32" />
            </WhereParameters>
            <InsertParameters>
                <asp:Parameter Name="WEB_NETWORK_SEARCH" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="WEB_NETWORK_SEARCH" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
