<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACASafeHarborCodes.aspx.vb"
    Inherits="Groups_ACASafeHarborCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmACASafeHarborCode" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACASafeHarborCode" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACASafeHarborCode" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rjmACASafeHarborCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACASafeHarborCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACASafeHarborCode" LoadingPanelID="ralpACASafeHarborCode" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACASafeHarborCode" runat="server">
            <script type="text/javascript">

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
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function ACASafeHarborCodes_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgACASafeHarborCode_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.75;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgACASafeHarborCode_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgACASafeHarborCode")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblACASafeHarborCode" runat="server" style="table-layout: fixed;" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgACASafeHarborCode" runat="server" DataSourceID="edsACASafeHarbor"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false"
                        GroupPanelPosition="Top" AllowSorting="True" Width="100%">
                        <ValidationSettings ValidationGroup="vgACASafeHarborCode" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgACASafeHarborCode_OnGridCreated" OnCommand="rgACASafeHarborCode_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_SAFE_HAR_COD_ID" CommandItemDisplay="top"
                            EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmdItmTmplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Safe Harbor Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Safe Harbor Code" CommandName="InitInsert"
                                                ToolTip="Add Safe Harbor Code" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACASafeHarborCode"
                                    HeaderStyle-Width="50px">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="SAFE_HARBOR_CODE" FilterControlAltText="Filter SAFE_HARBOR_CODE column"
                                    HeaderText="Safe Harbor Code" SortExpression="SAFE_HARBOR_CODE" UniqueName="SAFE_HARBOR_CODE"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFrmTypCode" runat="server" Text='<%# Eval("SAFE_HARBOR_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbACASafeHarborCode" runat="server" MaxLength="5" TabIndex="1"
                                            Text='<%# Bind("SAFE_HARBOR_CODE") %>' Width="80%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandACASafeHarborCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvACASafeHarborCode" runat="server" ControlToValidate="rtbACASafeHarborCode"
                                            Display="Dynamic" ErrorMessage="Please enter<br>Safe Harbor Code" ForeColor="Red"
                                            ValidationGroup="vgACASafeHarborCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="125" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("DESCRIPTION") %>'
                                            Style="text-transform: uppercase" Width="70%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgACASafeHarborCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" SortExpression="DISPLAY_FLAG"
                                    HeaderText="Display?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDisplayFlag" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACASafeHarborCodes_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbDisplayFlag" runat="server" Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "False", IF(Eval("DISPLAY_FLAG") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbDisplayFlag" runat="server" TabIndex="3" Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "False", IF(Eval("DISPLAY_FLAG") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsACASafeHarbor" runat="server" ConnectionString="name=AdminACAEntities"
                        DefaultContainerName="AdminACAEntities" EnableFlattening="False" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="ACA_SAFE_HARBOR_CODES" OrderBy="it.DISPLAY_FLAG DESC,it.SAFE_HARBOR_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
