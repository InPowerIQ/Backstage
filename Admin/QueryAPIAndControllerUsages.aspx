<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QueryAPIAndControllerUsages.aspx.vb" Inherits="Admin_QueryAPIAndControllerUsages" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmQueryApiUsages" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpQueryApi" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmQueryApi" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramQueryApi" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblQueryAPIContUsages">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblQueryAPIContUsages" LoadingPanelID="ralpQueryApi" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbQueryApi" runat="server">
            <script type="text/javascript">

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

                function GridCreated(sender, args) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var scrollArea = sender.GridDataDiv;
                    var decideHeight = 490;
                    if (sender.get_id() == "rgQueryApi" || sender.get_id() == "rgControllerUsages") {
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblQueryAPIContUsages" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td style="padding-top: 5px;">
                    <telerik:RadTabStrip ID="rtsQueryAPIContUsages" runat="server" MultiPageID="rmpQueryAPIContUsages" AutoPostBack="true">
                        <Tabs>
                            <telerik:RadTab Text="Query API Usages" PageViewID="rpvQueryAPIUsages" Value="QueryAPIUsages" Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Controller Usages" PageViewID="rpvControllerUsages" Value="ControllerUsages">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpQueryAPIContUsages" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvQueryAPIUsages" runat="server">
                            <div id="divQueryApi" runat="server">
                                <telerik:RadGrid ID="rgQueryApi" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="10" AllowPaging="true" PageSize="20"
                                    DataSourceID="sdsQueryApi" PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="false" GroupingSettings-CaseSensitive="false"
                                    HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" AllowAutomaticInserts="true" AllowMultiRowSelection="false">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                        <ClientEvents OnGridCreated="GridCreated" />
                                    </ClientSettings>
                                    <MasterTableView ClientDataKeyNames="mvc_app_name, mvc_cont_name, mvc_act_name, action_comments, api_app_name, api_cont_name, api_act_name, pkg_name, prc_name, api_comments"
                                        AllowMultiColumnSorting="true" DataSourceID="sdsQueryApi" AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblApiUsages" runat="server" Text="Query API Usages"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                            CommandName="ShowFilter">
                                                        </asp:LinkButton>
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
                                                No records to display.
                                            </div>
                                        </NoRecordsTemplate>
                                        <ColumnGroups>
                                            <telerik:GridColumnGroup HeaderText="MVC Action" Name="MVC" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                            </telerik:GridColumnGroup>
                                            <telerik:GridColumnGroup HeaderText="API Action" Name="API" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                            </telerik:GridColumnGroup>
                                        </ColumnGroups>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Application Name" DataField="mvc_app_name" UniqueName="mvc_app_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="50%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="45%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="45%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Controller Name" DataField="mvc_cont_name" UniqueName="mvc_cont_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="60%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Action Name" DataField="mvc_act_name" UniqueName="mvc_act_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Comments" DataField="action_comments" UniqueName="action_comments" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="50%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="60%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Application Name" DataField="api_app_name" UniqueName="api_app_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="50%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="40%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Controller Name" DataField="api_cont_name" UniqueName="api_cont_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="60%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Action Name" DataField="api_act_name" UniqueName="api_act_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Package Name" DataField="pkg_name" UniqueName="pkg_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Procedure Name" DataField="prc_name" UniqueName="prc_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Comments" DataField="api_comments" UniqueName="api_comments" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="API" FilterControlWidth="50%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="60%" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsQueryApi" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                            </div>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvControllerUsages" runat="server">
                            <div id="divControllerUsages" runat="server">
                                <telerik:RadGrid ID="rgControllerUsages" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="10" AllowPaging="true" PageSize="20"
                                    DataSourceID="sdsControllerUsages" PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="false" GroupingSettings-CaseSensitive="false"
                                    HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" AllowAutomaticInserts="true" AllowMultiRowSelection="false">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                        <ClientEvents OnGridCreated="GridCreated" />
                                    </ClientSettings>
                                    <MasterTableView ClientDataKeyNames="application_name, calling_controller_name, called_controller_name" AllowMultiColumnSorting="true" 
                                        DataSourceID="sdsControllerUsages" AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top">
                                        <CommandItemSettings />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblControllerUsages" runat="server" Text="Controller Usages"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilterContUsages" runat="server" Text="Clear Filter" ToolTip="Clear Filter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilterContUsages" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                            CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefContUsages" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display.
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Application Name" DataField="application_name" UniqueName="application_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Calling Controller Name" DataField="calling_controller_name" UniqueName="calling_controller_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Called Controller Name" DataField="called_controller_name" UniqueName="called_controller_name" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" ColumnGroupName="MVC" FilterControlWidth="80%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsControllerUsages" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                            </div>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
