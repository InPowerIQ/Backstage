<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanNetworks.ascx.vb"
    Inherits="Tools_ucPlanNetworks" %>
<asp:HiddenField ID="hfNetworkplanID" runat="server" />
<telerik:RadScriptBlock ID="rsbNetworks" runat="server">
    <script language="javascript" type="text/javascript">

        function rgPlanNetworks_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (200 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (200 * 0.67) + "px";
            }
        }

        function NetworkInsert_Click(sender) {
            var NetWorkGrid = $find("<%= rgPlanNetworks.ClientID %>");
            if (document.getElementById("<%= hfNetworkplanID.ClientID %>").value == "") {
                alert("Please select a Plan or save if this is a new Plan");
            }
            else if (document.getElementById("<%= hfNetInitEdit.ClientID %>").value == "Yes") {
                alert("Please save or cancel the Plan Changes");
            }
            else {
                NetWorkGrid.get_batchEditingManager().addNewRecord(NetWorkGrid.get_masterTableView());
            }
            return false;
        }

        function RebindGridButton_onClientClick(sender) {
            var PlanNetworkgrid = $find("<%= rgPlanNetworks.ClientID %>");
            var PlanNetworkChanges = PlanNetworkgrid.get_batchEditingManager().hasChanges(PlanNetworkgrid.get_masterTableView());
            if (PlanNetworkChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }

        function rgPlanNetworks_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var NwItmIndx = 0; NwItmIndx < $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().get_dataItems().length; NwItmIndx++) {
                    var Nwdatarow = $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().get_dataItems()[NwItmIndx];
                    if (Nwdatarow.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(Nwdatarow, "PlanNetDelete").style.visibility = "hidden";
                    else
                        break;
                }
            }

        }

        function rgPlanNetworks_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var NwItmIndx = 0; NwItmIndx < $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().get_dataItems().length; NwItmIndx++) {
                    var Nwdatarow = $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().get_dataItems()[NwItmIndx];
                    if (Nwdatarow.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(Nwdatarow, "PlanNetDelete").style.visibility = "";
                    else
                        break;
                }
            }

        }

        function rcbNetworks_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
        function ibSaveChanges_OnClientClick(sender) {
            var PlanNetworkgrid = $find("<%= rgPlanNetworks.ClientID %>");
            PlanNetworkgrid.get_batchEditingManager().saveChanges(PlanNetworkgrid.get_masterTableView());
            return false;
        }

        function lnkPlnNetClearFilter_OnClientClick(sender) {
            var PlanNetworkgrid = $find("<%= rgPlanNetworks.ClientID %>");
            var PlanNetworkChanges = PlanNetworkgrid.get_batchEditingManager().hasChanges(PlanNetworkgrid.get_masterTableView());
            if (PlanNetworkChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }
        function rgPlanNetworks_OnCommand(sender, args) {
            var PlanNetworkChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (PlanNetworkChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }
        function ibCancelChanges_OnClientClick(sender) {
            var PlanNetworkgrid = $find("<%= rgPlanNetworks.ClientID %>");
            PlanNetworkgrid.get_batchEditingManager().cancelChanges(PlanNetworkgrid.get_masterTableView());
            return false;
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblNetworks" runat="server" width="100%">
    <tr>
        <td>
            <asp:HiddenField ID="hfNetwork" runat="server" Value="Yes" />
            <asp:HiddenField ID="hfNetInitEdit" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgPlanNetworks" runat="server" DataSourceID="edsPlanProviderNetworks"
                Width="50%" GroupPanelPosition="Top" resolvedrendermode="Classic" AllowAutomaticUpdates="false"
                AllowAutomaticInserts="True" AllowAutomaticDeletes="True">
                <ValidationSettings ValidationGroup="vgNetworks" EnableValidation="true" EnableModelValidation="true"
                    CommandsToValidate="PerformInsert" />
                <ClientSettings>
                    <ClientEvents OnBatchEditOpened="rgPlanNetworks_OnBatchEditOpened" OnGridCreated="rgPlanNetworks_OnGridCreated"
                        OnBatchEditClosed="rgPlanNetworks_OnBatchEditClosed" OnCommand="rgPlanNetworks_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_NET_ID" DataSourceID="edsPlanProviderNetworks"
                    CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="Click">
                    <CommandItemSettings AddNewRecordText="Add Networks" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return NetworkInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Networks" OnClientClick="return NetworkInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 70px; white-space: nowrap;" align="right">
                                    <asp:LinkButton ID="lnkPlnNetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkPlnNetClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px; white-space: nowrap;">
                                    <asp:LinkButton ID="lnkPlnNetFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkPlnNetClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                            DataType="System.String" SortExpression="PARTIES.PTY_NUM" HeaderText="Networks"
                            UniqueName="PtyNetworks" AutoPostBackOnFilter="true" FilterControlWidth="50%"
                            CurrentFilterFunction="StartsWith" AllowFiltering="true">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbNetworks" runat="server" DataSourceID="edsNetworks" DataTextField="PTY_NUM"
                                    OnClientKeyPressing="rcbNetworks_OnClientKeyPressing" DataValueField="PTY_ID"
                                    ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" Filter="StartsWith"
                                    HighlightTemplatedItems="true" EmptyMessage="Select">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblImpNwk" SkinID="clserror" runat="server" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvNetwork" ForeColor="Red" runat="server" ErrorMessage="Please select Network"
                                    InitialValue="" ControlToValidate="rcbNetworks" Display="Dynamic" ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPtyNetworks" runat="server" Text='<%# Eval("PARTIES.PTY_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="PlanNetDelete" ConfirmTextFormatString="Are you sure you want to delete this Network - {0}?"
                            ConfirmTextFields="PARTIES.PTY_NUM">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                    <BatchEditingSettings EditType="Row" SaveAllHierarchyLevels="true" />
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Label ID="lblPlnNwkErrMsg" runat="server" Text="" ForeColor="Red"></asp:Label>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsPlanProviderNetworks" runat="server" DefaultContainerName="SetupPlanDetailsModel"
    EnableFlattening="False" EntitySetName="PLAN_PROVIDER_NETWORKS" Include="PARTIES"
    OrderBy="it.PARTIES.PTY_NUM" EnableDelete="True" EnableInsert="True" EnableUpdate="false">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfNetworkplanID" Name="PLN_ID" DbType="Int32" PropertyName="Value" />
    </WhereParameters>
    <InsertParameters>
        <asp:ControlParameter ControlID="hfNetworkplanID" Name="PLN_ID" DbType="Int32" PropertyName="Value" />
    </InsertParameters>
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsNetworks" runat="server" AutoGenerateOrderByClause="false"
    DefaultContainerName="SetupPlanDetailsModel" EnableFlattening="False" EntitySetName="NETWORK_VIEW"
    Select="it.[PTY_ID], it.[PTY_NUM]" OrderBy="it.PTY_NUM">
</asp:EntityDataSource>
<table>
    <tr>
        <td>
            <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
        </td>
    </tr>
</table>
