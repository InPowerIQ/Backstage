<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanCoverages.ascx.vb"
    Inherits="Tools_ucPlanCoverages" %>
<asp:HiddenField ID="hfCoveragevTypId" runat="server" />
<telerik:RadScriptBlock ID="rsbCoverages" runat="server">
    <script language="javascript" type="text/javascript">

        function rgPlanCoverages_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.67) + "px";
            }
        }

        function CoverageInsert_Click(sender) {
            var NetWorkGrid = $find("<%= rgPlanCoverages.ClientID %>");
            if (document.getElementById("<%= hfCoveragevTypId.ClientID %>").value == "") {
                alert("Please select a Plan or save if this is a new Plan");
            }
            else if (document.getElementById("<%= hfCvgInitEdit.ClientID %>").value == "Yes") {
                alert("Please save or cancel the Plan Changes");
            }
            else {
                NetWorkGrid.get_batchEditingManager().addNewRecord(NetWorkGrid.get_masterTableView());
            }
            return false;
        }

        function RebindGridButton_OnClientClick(sender) {
            var PlanCoveragesgrid = $find("<%= rgPlanCoverages.ClientID %>");
            var PlanCoverageChanges = PlanCoveragesgrid.get_batchEditingManager().hasChanges(PlanCoveragesgrid.get_masterTableView());
            if (PlanCoverageChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }

        function rgPlanCoverages_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "CoverageDelete").style.visibility = "hidden";
                    else
                        break;
                }
            }
        }

        function rgPlanCoverages_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanCoverages.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "CoverageDelete").style.visibility = "";
                    else
                        break;
                }
            }
        }

        function rcbCoveragetype_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
        function ibSaveChanges_OnClientClick(sender) {
            var PlanCoveragesgrid = $find("<%= rgPlanCoverages.ClientID %>");
            PlanCoveragesgrid.get_batchEditingManager().saveChanges(PlanCoveragesgrid.get_masterTableView());
            return false;
        }

        function lnkPlnClearFilter_OnClientClick(sender) {
            var PlanCoveragesgrid = $find("<%= rgPlanCoverages.ClientID %>");
            var PlanCoverageChanges = PlanCoveragesgrid.get_batchEditingManager().hasChanges(PlanCoveragesgrid.get_masterTableView());
            if (PlanCoverageChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }
        function rgPlanCoverages_OnCommand(sender, args) {
            var PlanCoverageChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (PlanCoverageChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }
        function ibCancelChanges_OnClientClick(sender) {
            var PlanCoveragesgrid = $find("<%= rgPlanCoverages.ClientID %>");
            PlanCoveragesgrid.get_batchEditingManager().cancelChanges(PlanCoveragesgrid.get_masterTableView());
            return false;
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblCoverages" runat="server" width="100%">
    <tr>
        <td>
            <asp:HiddenField ID="hfCoverage" runat="server" Value="Yes" />
            <asp:HiddenField ID="hfCvgInitEdit" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgPlanCoverages" runat="server" AllowAutomaticInserts="True"
                AllowAutomaticDeletes="True" DataSourceID="edsCoverage" GroupPanelPosition="Top"
                AllowAutomaticUpdates="false" Width="50%" resolvedrendermode="Classic">
                <ValidationSettings ValidationGroup="vgCoverages" EnableValidation="true" EnableModelValidation="true"
                    CommandsToValidate="PerformInsert" />
                <ClientSettings>
                    <ClientEvents OnBatchEditOpened="rgPlanCoverages_OnBatchEditOpened" OnBatchEditClosed="rgPlanCoverages_OnBatchEditClosed"
                        OnGridCreated="rgPlanCoverages_OnGridCreated" OnCommand="rgPlanCoverages_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_CVG_ID" CommandItemDisplay="Top"
                    EditMode="Batch" DataSourceID="edsCoverage" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="Click">
                    <CommandItemSettings AddNewRecordText="Add Coverages" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return CoverageInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Coverages" OnClientClick="return CoverageInsert_Click(this);"></asp:LinkButton>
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
                                    <asp:LinkButton ID="lnkPlnCvgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px; white-space: nowrap;">
                                    <asp:LinkButton ID="lnkPlnCvgFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="COVERAGE_TYPES.CVG_TYP_CODE" FilterControlAltText="Filter COVERAGE_TYPES.CVG_TYP_CODE column"
                            HeaderText="Coverages" SortExpression="COVERAGE_TYPES.CVG_TYP_CODE" UniqueName="CvgTyp"
                            AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="50%" CurrentFilterFunction="StartsWith">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbCoveragetype" runat="server" DataSourceID="edsCoverageTypes"
                                    DataTextField="CVG_TYP_CODE" DataValueField="CVG_TYP_ID" MarkFirstMatch="true"
                                    OnClientKeyPressing="rcbCoveragetype_OnClientKeyPressing" Filter="StartsWith"
                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblCovrages" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCoverage" runat="server" ControlToValidate="rcbCoveragetype"
                                    InitialValue="" Display="Dynamic" ErrorMessage="Please select Coverage" ValidationGroup="vgCoverages"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCvgType" runat="server" Text='<%# Eval("COVERAGE_TYPES.CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="90%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="CoverageDelete" Visible="true" ConfirmTextFields="COVERAGE_TYPES.CVG_TYP_CODE"
                            ConfirmTextFormatString="Are you sure you want to delete this Coverage - {0}?">
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColoum1" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                    <BatchEditingSettings EditType="Row" SaveAllHierarchyLevels="true"></BatchEditingSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCoverage" runat="server" DefaultContainerName="SetupPlanModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="false"
                EntitySetName="PLAN_COVERAGE_TYPES" Include="COVERAGE_TYPES" OrderBy="it.COVERAGE_TYPES.CVG_TYP_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfCoveragevTypId" PropertyName="Value" DbType="Int32"
                        Name="PLN_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfCoveragevTypId" PropertyName="Value" DbType="Int32"
                        Name="PLN_ID" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsCoverageTypes" runat="server" DefaultContainerName="SetupPlanModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="COVERAGE_TYPES">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <asp:Label ID="lblCoverageErrMsg" runat="server" Text="" ForeColor="Red"></asp:Label>
            <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
        </td>
    </tr>
</table>
