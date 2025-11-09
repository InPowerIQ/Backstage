<%@ Control Language="VB" AutoEventWireup="false" CodeFile="UcHistroy.ascx.vb" Inherits="Tools_UcHistroy" %>
<telerik:RadScriptBlock ID="rsbHistory" runat="server">
    <script type="text/javascript">

        function rgCustHistroy_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 250;
            var rwCustHist = $find("<%= rwCustHist.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }

            if (rwCustHist != null) {
                rwCustHist.set_height(document.getElementById("<%= tblHist.ClientID %>").clientHeight + 55 + "px");
            }
        }

        function rwCustHist_OnClientShow(sender, args) {
            rgCustHistroy_GridCreated($find("<%= rgCustHistroy.ClientID %>"), '');
        }

    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfCustHistoryID" runat="server" />
<table id="tblHistory" width="100%" runat="server" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwCustHist" runat="server" Modal="true" Title="Customer Service Call History"
                ReloadOnShow="true" VisibleStatusbar="false" Behaviors="Move,Close, Resize" Height="130px"
                Width="790px" OnClientShow="rwCustHist_OnClientShow" EnableShadow="true">
                <ContentTemplate>
                    <table id="tblHist" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCustHistroy" runat="server" DataSourceID="edsCustServHistroy"
                                    GridLines="None" Width="100%">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        <ClientEvents OnGridCreated="rgCustHistroy_GridCreated" />
                                    </ClientSettings>
                                    <MasterTableView EditMode="InPlace" AutoGenerateColumns="False" DataKeyNames="CST_CALL_HIS_ID"
                                        DataSourceID="edsCustServHistroy" AllowMultiColumnSorting="true">
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="TIMESTAMP" DataType="System.DateTime" FilterControlAltText="Filter TIMESTAMP column"
                                                HeaderText="Time" SortExpression="Time" UniqueName="TIMESTAMP">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTime" runat="server" SkinID="NoBold" Text='<%# Eval("TIMESTAMP", "{0:MM-dd-yyyy hh:mm:ss tt}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CST_STATUS" FilterControlAltText="Filter CST_STATUS column"
                                                HeaderText="Cst Status" SortExpression="Cst Status" UniqueName="CST_STATUS">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCstStatus" runat="server" SkinID="NoBold" Text='<%# Eval("CST_STATUS") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CS_ORG_USR_ID" DataType="System.Int32" FilterControlAltText="Filter CS_ORG_USR_ID column"
                                                HeaderText="CS Rep" SortExpression="CS Rep" UniqueName="CS_ORG_USR_ID">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCsRep" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RESOLV_ORG_USR_ID" DataType="System.Int32"
                                                FilterControlAltText="Filter RESOLV_ORG_USR_ID column" HeaderText="Resolver"
                                                SortExpression="Resolver" UniqueName="RESOLV_ORG_USR_ID">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblResolver" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS1.USERNAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                HeaderText="Created By" SortExpression="Created By" UniqueName="CREATED_BY">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCreated" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsCustServHistroy" runat="server" ConnectionString="name=EnrollmentEntities"
    DefaultContainerName="EnrollmentEntities" EnableDelete="True" EnableFlattening="False"
    Include="ORGANIZATION_USERS, ORGANIZATION_USERS1" EnableInsert="True" EnableUpdate="True"
    EntitySetName="CUST_SERV_CALL_HISTORIES" Where="it.CST_CALL_ID=@CST_CALL_ID"
    OrderBy="it.TIMESTAMP DESC">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfCustHistoryID" Name="CST_CALL_ID" PropertyName="Value"
            DbType="Int32" />
    </WhereParameters>
</asp:EntityDataSource>
