<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupCustomerService.ascx.vb"
    Inherits="Tools_ucCustomerService" %>
<telerik:RadScriptBlock ID="rsCustomerService" runat="server">
    <script language="javascript" type="text/javascript">

        function rgCustomerService_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.67) + "px";
            }

        }
        function lnkCSComment_OnClientClick(sender) {
            var comment = document.getElementById(sender.id).innerHTML;
            $find("<%= rtbCSComment.ClientID %>").set_value(comment);
            $find("<%=rwCSComment.ClientID %>").show();
            return false;
        }

        function PreventBackSpaceTemp(sender, e) {

            if (sender.readOnly) {
                var evt = e || window.event;
                if (evt) {
                    var keyCode = evt.charCode || evt.keyCode;
                    if (keyCode === 8) {
                        if (evt.preventDefault) {
                            evt.preventDefault();
                        } else {
                            evt.returnValue = false;
                        }
                    }
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblCustomerService" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfGrpCustServID" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgCustomerService" runat="server" DataSourceID="edsCustomerService"
                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%"
                AllowFilteringByColumn="false">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" FrozenColumnsCount="1" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgCustomerService_OnGridCreated" />
                </ClientSettings>
                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="False" DataKeyNames="CST_CALL_ID"
                    AllowMultiColumnSorting="true" DataSourceID="edsCustomerService">
                    <CommandItemSettings AddNewRecordText="Customer Service" ShowAddNewRecordButton="true"
                        ShowRefreshButton="true" />
                    <CommandItemTemplate>
                        <table id="tblCustServCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        CommandName="InitInsert" Visible="false" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:Label ID="lblCustServCmdItmTxt" runat="server" Text="Customer Service" SkinID="NoBold"></asp:Label>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkGrpCustmClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkGrpCustmFilt" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                        <telerik:GridBoundColumn DataField="CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE" FilterControlAltText="Filter CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE column"
                            HeaderText="Call Type" SortExpression="CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE"
                            UniqueName="CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CALLED_BY" FilterControlAltText="Filter CALLED_BY column"
                            HeaderText="Called By" SortExpression="CALLED_BY" UniqueName="CALLED_BY" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CONTACT_INFO" FilterControlAltText="Filter CONTACT_INFO column"
                            HeaderText="Contact Info" SortExpression="CONTACT_INFO" UniqueName="CONTACT_INFO"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridTemplateColumn DataField="CS_REP_COMMENT" FilterControlAltText="Filter CS_REP_COMMENT"
                            HeaderText="CS Comment" SortExpression="CS_REP_COMMENT" UniqueName="CS_REP_COMMENT"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:LinkButton ID="lnkCSComment" runat="server" Text='<%# Eval("CS_REP_COMMENT") %>'
                                    Width="20px" OnClientClick="return lnkCSComment_OnClientClick(this)" ForeColor="Blue">
                                </asp:LinkButton>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="260px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="260px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CALL_TIME" DataType="System.DateTime" FilterControlAltText="Filter CALL_TIME column"
                            HeaderText="Call Time" SortExpression="CALL_TIME" UniqueName="CALL_TIME" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:Label ID="lblCallTime" runat="server" SkinID="NoBold" Text='<%# Eval("CALL_TIME", "{0:MM-dd-yyyy hh:mm:ss tt}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="145px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="145px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridBoundColumn DataField="CST_SOURCE" FilterControlAltText="Filter CST_SOURCE column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Source"
                            SortExpression="CST_SOURCE" UniqueName="CST_SOURCE" FilterControlWidth="70%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CST_STATUS" FilterControlAltText="Filter CST_STATUS column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Status"
                            SortExpression="CST_STATUS" UniqueName="CST_STATUS" FilterControlWidth="70%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ORGANIZATION_USERS.USERNAME" FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="CS Rep"
                            SortExpression="ORGANIZATION_USERS.USERNAME" UniqueName="CSREP" FilterControlWidth="70%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ORGANIZATION_USERS.USERNAME" FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Resolver"
                            SortExpression="ORGANIZATION_USERS.USERNAME" UniqueName="RESOLVER" FilterControlWidth="70%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridTemplateColumn DataField="RESOLVED_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter RESOLVED_DATE column" HeaderText="Res. Date" SortExpression="RESOLVED_DATE"
                            UniqueName="RESOLVED_DATE" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:Label ID="lblResDate" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVED_DATE", "{0:MM-dd-yyyy hh:mm:ss tt}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="145px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="145px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridBoundColumn DataField="RESOLVER_COMMENT" FilterControlAltText="Filter RESOLVER_COMMENT column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Resolver Comment"
                            SortExpression="RESOLVER_COMMENT" UniqueName="RESOLVER_COMMENT" FilterControlWidth="70%">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="260px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="260px" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCustomerService" runat="server" ConnectionString="name=SetGroupsEntities"
                DefaultContainerName="SetGroupsEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="CUSTOMER_SERVICE_CALLS"
                Include="CUST_SERVICE_CALL_TYPES,ORGANIZATION_USERS" OrderBy="it.CALL_TIME DESC">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfGrpCustServID" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </WhereParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwCSComment" runat="server" Title="CS Comments" Width="600px"
                Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
                <ContentTemplate>
                    <telerik:RadTextBox ID="rtbCSComment" ReadOnly="true" runat="server" TextMode="MultiLine"
                        Width="575px" Height="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
