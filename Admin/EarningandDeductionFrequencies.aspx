<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EarningandDeductionFrequencies.aspx.vb"
    Inherits="Admin_EarningandDeductionFrequencies" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEarningandDeductionFrequencies" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEarningandDeductionFrequencies" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEarningandDeductionFrequencies" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEarningandDeductionFrequencies" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEarningandDeductionFrequencies">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEarningandDeductionFrequencies" LoadingPanelID="ralpEarningandDeductionFrequencies" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEarningandDeductionFrequencies" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rgEarningandDeductionFrequencies_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 150;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";                        
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";                       
                    }
                }

                window.onresize = function () {
                    rgEarningandDeductionFrequencies_OnGridCreated($find("<%= rgEarningandDeductionFrequencies.ClientID%>"), ' ');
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
        <table id="tblEarningandDeductionFrequencies" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEarningandDeductionFrequencies" runat="server" DataSourceID="edsEarningandDeductionFrequencies"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="false"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                        Width="100%" AllowSorting="True">
                        <ValidationSettings ValidationGroup="ValEarningandDeductionFrequencies" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEarningandDeductionFrequencies_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="EARN_DED_FRQ_ID"
                            DataSourceID="edsEarningandDeductionFrequencies" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Earning and Deduction Frequency" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Earning and Deduction Frequency" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Earning and Deduction Frequency"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEarningandDeductionFrequencies"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FRQ_CODE" FilterControlAltText="Filter FRQ_CODE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Frequency"
                                    SortExpression="FRQ_CODE" UniqueName="FRQ_CODE" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFrequency" runat="server" MaxLength="10" Text='<%# Bind("FRQ_CODE") %>'
                                            Width="80%" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManFrequency" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFrequency" runat="server" ControlToValidate="rtbFrequency"
                                            Display="Dynamic" ErrorMessage="Please enter Frequency" ForeColor="Red" ValidationGroup="ValEarningandDeductionFrequencies">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFRQ_CODE" runat="server" Text='<%# Eval("FRQ_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" TabIndex="2" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValEarningandDeductionFrequencies">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EARN_DEDUCTION_FLAG" HeaderText="Earnings Deductions?"
                                    FilterControlAltText="Filter EARN_DEDUCTION_FLAG column" SortExpression="EARN_DEDUCTION_FLAG"
                                    UniqueName="EARN_DEDUCTION_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEarnDedFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EARN_DEDUCTION_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEarnDedFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEarnDedFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbEarnDedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EARN_DEDUCTION_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EARN_DEDUCTION_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEarn_Deduction_Flag" runat="server" Checked='<%# IIF(Eval("EARN_DEDUCTION_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEarn_Deduction_Flag" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEarn_Deduction_Flag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EARN_DEDUCTION_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LIMIT_FLAG" FilterControlAltText="Filter LIMIT_FLAG column"
                                    HeaderText="Deduction Limit?" SortExpression="LIMIT_FLAG" UniqueName="LIMIT_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbLimitFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("LIMIT_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbLimitFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbLimitFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbLimitFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("LIMIT_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("LIMIT_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbLimit_Flag" runat="server" Checked='<%# IIF(Eval("LIMIT_FLAG")="Y","True","False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbLimit_Flag" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbLimit_Flag" runat="server" Enabled="false" Checked='<%# IIF(Eval("LIMIT_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Earning and Deduction Frequency - {0}?"
                                    ConfirmTextFields="FRQ_CODE" UniqueName="DeleteEarningandDeductionFrequencies">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEarningandDeductionFrequencies" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="EARN_DED_FREQUENCIES" EnableDelete="true"
                        EnableInsert="true" EnableUpdate="true" OrderBy="it.FRQ_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="LIMIT_FLAG" DbType="String" />
                            <asp:Parameter Name="EARN_DEDUCTION_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="EARN_DEDUCTION_FLAG" DbType="String" />
                            <asp:Parameter Name="LIMIT_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
