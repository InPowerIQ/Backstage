<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ProviderTitles.aspx.vb"
    Inherits="PM_ProviderTitles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmProviderTitles" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpProviderTitles" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramProviderTitles" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblProviderTitles">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblProviderTitles" LoadingPanelID="ralpProviderTitles" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbProviderTitles" runat="server">
            <script type="text/javascript" language="javascript">


                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rgProviderTitles_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 190) + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgProviderTitles_OnGridCreated($find("<%= rgProviderTitles.ClientID %>"), '');
                }
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }

                function rgProviderTitles_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbProviderTitles.click();
                    }
                }
            
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCertifyMessage" runat="server" >
                    <tr>
                <td align="left" style="width:150px;">
                    <telerik:RadButton ID="rbProviderTitles" runat="server" Text="Get Provider Titles (F8)">
                    </telerik:RadButton>
                </td>
                <td >
                    <asp:Label ID="lblCertifyMessage" runat="server" ForeColor="Red" Text="For all medical providers who will be certifying visits, the &quot;Non-Medical Providers&quot; box must remain UNCHECKED."></asp:Label>
                </td>
            </tr>

        </table>
        <table id="tblProviderTitles" runat="server" width="80%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgProviderTitles" runat="server" DataSourceID="EDSProviderTitles"
                        GroupPanelPosition="Top" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" ResolvedRenderMode="Classic" CellSpacing="-1" GridLines="None"
                        AllowSorting="true" AllowFilteringByColumn="false" OnKeyDown="rgProviderTitles_OnKeyDown(event);">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="rgProviderTitles_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="EDSProviderTitles" EditMode="InPlace"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="PRO_TIT_ID">
                            <CommandItemSettings AddNewRecordText="Add Provider Title" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmdProvider" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip = "Add Provider Title" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkProvoider" runat="server" Text="Add Provider Title" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ProvidTitEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="TITLE" FilterControlAltText="Filter TITLE column"
                                    HeaderText="Title" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="70%" SortExpression="TITLE" UniqueName="TITLE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbTitle" runat="server" Width="80%" MaxLength="10" Text='<%# Bind("TITLE") %>'
                                            TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblRfTitle" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="rtbTitle"
                                            Display="Dynamic" ErrorMessage="Please enter Title" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTitle" runat="server" SkinID="NoBold" Text='<%# Eval("TITLE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="false" HeaderText="Description"
                                    CurrentFilterFunction="StartsWith" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="90%" MaxLength="255"
                                            Text='<%# Bind("DESCRIPTION") %>' TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                    FilterControlWidth="30%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                    AutoPostBackOnFilter="false" AllowSorting="false">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbDisplay" runat="server" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbDisplay" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDisplay" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_CREATION_BY_USER_FLAG" FilterControlAltText="Filter ALLOW_CREATION_BY_USER_FLAG column"
                                    HeaderText="Non Medical Provider?" SortExpression="ALLOW_CREATION_BY_USER_FLAG" FilterControlWidth="30%"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="false"
                                    UniqueName="ALLOW_CREATION_BY_USER_FLAG" AllowSorting="false">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbUserEdit" runat="server" Checked='<%# If(Eval("ALLOW_CREATION_BY_USER_FLAG") Is DBNull.Value, "True", IIF(Eval("ALLOW_CREATION_BY_USER_FLAG")="Y","True","False")) %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbUserEdit" runat="server" Checked='<%# IIF(Eval("ALLOW_CREATION_BY_USER_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAllowCreation" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_CREATION_BY_USER_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ProvidTitDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Provider Title - {0}?"
                                    ConfirmTextFields="TITLE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="EDSProviderTitles" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                        OrderBy="it.TITLE" EnableInsert="True" EnableUpdate="True" EntitySetName="PROVIDER_TITLES">
                        <InsertParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </InsertParameters>
                        <InsertParameters>
                            <asp:Parameter Name="ALLOW_CERTIFY_FLAG" DbType="String" DefaultValue="N"/>
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </UpdateParameters>
                        <InsertParameters>
                            <asp:Parameter Name="ALLOW_CREATION_BY_USER_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ALLOW_CREATION_BY_USER_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                    <asp:HiddenField ID="hfProvider" runat="server" />
                </td>
            </tr>
        </table>
        <br />
    </div>
    </form>
</body>
</html>
