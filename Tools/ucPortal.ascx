<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPortal.ascx.vb" Inherits="Tools_ucPortal" %>
<asp:HiddenField ID="hfPortGrpInsID" runat="server" />
<telerik:RadScriptBlock ID="rsbPortal" runat="server">
    <script language="javascript" type="text/javascript">

        function rgportal_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (220 > dataHeight) {

                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (220 * 0.67) + "px";
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblPortal" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgportal" runat="server" CellSpacing="0" DataSourceID="edsPortal"
                GridLines="None" AllowAutomaticUpdates="True" AllowAutomaticInserts="true" Width="100%"
                AllowSorting="True">
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                    <ClientEvents OnGridCreated="rgportal_OnGridCreated" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_TXN_ID" DataSourceID="edsPortal"
                    CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                    <RowIndicatorColumn Visible="False">
                    </RowIndicatorColumn>
                    <CommandItemTemplate>
                        <table id="tblPortalCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:Label ID="lblCmdItemTempl" runat="server" Text="Portal"></asp:Label>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkPortalClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px">
                                    <asp:LinkButton ID="lnkPortalLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter PortalEditColumn column"
                            UniqueName="PortalEditColumn" InsertText="Save" UpdateText="Update">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE" DataType="System.String"
                            FilterControlAltText="Filter PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE column" HeaderText="Txn Type"
                            FilterControlWidth="85%" SortExpression="PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE"
                            UniqueName="PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPort" runat="server" SkinID="NoBold" Text='<%# Eval("PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPortTxn" runat="server" SkinID="NoBold" Text='<%# Eval("PORTAL_TXN_TYPES.PORT_TXN_TYPE_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="65%"
                            DataType="System.String" HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="COMPLETE_FLAG" FilterControlAltText="Filter COMPLETE_FLAG column"
                            DataType="System.String" HeaderText="Complete?" SortExpression="COMPLETE_FLAG"
                            FilterControlWidth="50%" UniqueName="COMPLETE_FLAG" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbComplete" runat="server" Enabled="true" Checked='<%# IIF(Eval("COMPLETE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="cbComplete" runat="server" />
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbComplete" runat="server" Enabled="false" Checked='<%# IIF(Eval("COMPLETE_FLAG")="Y","True","False") %>' />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SPECIAL_NOTES" FilterControlAltText="Filter SPECIAL_NOTES column"
                            DataType="System.String" HeaderText="Special Notes" SortExpression="SPECIAL_NOTES"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%"
                            UniqueName="SPECIAL_NOTES">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditSpclNotes" runat="server" SkinID="NoBold" Text='<%# Eval("SPECIAL_NOTES") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSpclNotes" runat="server" SkinID="NoBold" Text='<%# Eval("SPECIAL_NOTES") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="350px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SUBMITTED_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter SUBMITTED_DATE column" HeaderText="Submitted Date"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                            SortExpression="SUBMITTED_DATE" UniqueName="SUBMITTED_DATE">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditSubDate" runat="server" SkinID="NoBold" Text='<%# Eval("SUBMITTED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSubDate" runat="server" SkinID="NoBold" Text='<%# Eval("SUBMITTED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="APPROVED_DATE" DataType="System.DateTime"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlAltText="Filter APPROVED_DATE column"
                            HeaderText="Approved Date" FilterControlWidth="70%" SortExpression="APPROVED_DATE"
                            UniqueName="APPROVED_DATE">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditApproveDate" runat="server" SkinID="NoBold" Text='<%# Eval("APPROVED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblApproveDate" runat="server" SkinID="NoBold" Text='<%# Eval("APPROVED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="PortalEditColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsPortal" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="PORTAL_TRANSACTIONS" Include="PORTAL_TXN_TYPES"
    OrderBy="it.[APPROVED_DATE]DESC, it.[CREATION_DATE]DESC ">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfPortGrpInsID" PropertyName="Value" DbType="Int32"
            Name="P_GRP_INS_ID" />
    </WhereParameters>
    <InsertParameters>
        <asp:Parameter Name="COMPLETE_FLAG" DbType="String" DefaultValue="N" />
    </InsertParameters>
    <UpdateParameters>
        <asp:Parameter Name="COMPLETE_FLAG" DbType="String" DefaultValue="N" />
    </UpdateParameters>
</asp:EntityDataSource>
