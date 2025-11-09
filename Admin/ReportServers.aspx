<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReportServers.aspx.vb" Inherits="Admin_ReportServers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
      <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReportServers" runat="server">
    <telerik:RadScriptManager ID="rsmReportServers" runat="server">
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
        <telerik:RadScriptBlock ID="rsbReportServers" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgReportServers_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (320 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (320 * 0.67) + "px";
                    }
                    if ($find("<%= rgReportServers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgReportServers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpReportServers" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReportServers" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReportServers">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReportServers" LoadingPanelID="ralpReportServers" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblReportServers" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReportServers" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsReportServers" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valReportServers" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" FrozenColumnsCount="2" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgReportServers_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" DataKeyNames="REP_SVR_ID"
                            DataSourceID="edsReportServers" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Report Server" RefreshText= "" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>                            
                             <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return imgAddRecord_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Report Server" SkinID="NoBold"></asp:LinkButton>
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
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditReportServers column"
                                    UniqueName="EditReportServers" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="REP_SERVER_NAME" FilterControlAltText="Filter REP_SERVER_NAME column"
                                    FilterControlWidth="80%" HeaderText="Report Server" SortExpression="REP_SERVER_NAME"
                                    UniqueName="REP_SERVER_NAME">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbReportServer" runat="server" MaxLength="60" TabIndex="1"
                                            Text='<%# Bind("REP_SERVER_NAME") %>' Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandReportServer" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblReportPre" runat="server" OnPreRender="lblReportPre_OnPreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvReportServers" runat="server" ControlToValidate="rtbReportServer"
                                            Display="Dynamic" ErrorMessage="Please enter Report Server" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReportServer" runat="server" Text='<%# Eval("REP_SERVER_NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlWidth="90%" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="REP_HOSTNAME" FilterControlAltText="Filter REP_HOSTNAME column"
                                    HeaderText="Host Name" SortExpression="REP_HOSTNAME" UniqueName="REP_HOSTNAME">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbHostName" runat="server" MaxLength="50" TabIndex="2" Text='<%# Bind("REP_HOSTNAME") %>'
                                            Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandHostName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvHostName" runat="server" ControlToValidate="rtbHostName"
                                            Display="Dynamic" ErrorMessage="Please enter Host Name" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbHostName" runat="server" MaxLength="50" TabIndex="2" Text="10.70.0.56"
                                            Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManHostName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvINsHostName" runat="server" ControlToValidate="rtbHostName"
                                            Display="Dynamic" ErrorMessage="Please enter Host Name" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblHostName" runat="server" Text='<%# Eval("REP_HOSTNAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlWidth="90%" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="EXECUTABLE" FilterControlAltText="Filter EXECUTABLE column"
                                    HeaderText="Executable" SortExpression="EXECUTABLE" UniqueName="EXECUTABLE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbExecutable" runat="server" MaxLength="60" TabIndex="3"
                                            Text='<%# Bind("EXECUTABLE") %>' Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandExcutable" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvExecutable" runat="server" ControlToValidate="rtbExecutable"
                                            Display="Dynamic" ErrorMessage="Please enter Executable" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblExecutable" runat="server" Text='<%# Eval("EXECUTABLE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlWidth="90%" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="CONNECT_STRING" FilterControlAltText="Filter CONNECT_STRING column"
                                    HeaderText="Login" SortExpression="CONNECT_STRING" UniqueName="CONNECT_STRING">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbLogin" runat="server" MaxLength="60" TabIndex="4" Text='<%# Bind("CONNECT_STRING") %>'
                                            Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandLogin" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLogin" runat="server" ControlToValidate="rtbLogin"
                                            Display="Dynamic" ErrorMessage="Please enter Login" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbLogin" runat="server" LabelWidth="" MaxLength="60" Text="ecs/*******@ecsd"
                                            Width="90%" TabIndex="4">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManLoginTxt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvInsLogin" runat="server" ControlToValidate="rtbLogin"
                                            Display="Dynamic" ErrorMessage="Please enter Login" ForeColor="Red" ValidationGroup="valReportServers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLogin" runat="server" Text='<%# Eval("CONNECT_STRING") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column" AutoPostBackOnFilter="true"
                                    HeaderText="Active Flag" UniqueName="ACTIVE_FLAG" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkActiveFlag" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkActiveFlag" runat="server" Checked="false" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkActiveFlag" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="9%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteReportServers column"
                                    UniqueName="DeleteReportServers" ConfirmTextFields="REP_SERVER_NAME" ConfirmTextFormatString="Are you sure want to delete the Report Server - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReportServers" runat="server" ConnectionString="name=AdminScheduleEntities"
                        DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="REPORT_SERVERS">
                        <InsertParameters>
                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                            <asp:Parameter Name="REP_HOSTNAME" DbType="String" />
                            <asp:Parameter Name="CONNECT_STRING" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                            <asp:Parameter Name="REP_HOSTNAME" DbType="String" />
                            <asp:Parameter Name="CONNECT_STRING" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
