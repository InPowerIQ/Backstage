<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucVoluntaryDep.ascx.vb"
    Inherits="Tools_ucVoluntaryDep" %>
<asp:HiddenField ID="hfCvgPartId" runat="server" />
<asp:HiddenField ID="hfVolCOntext" runat="server" />
<telerik:RadScriptBlock ID="rsbVolDep" runat="server">
    <script language="javascript" type="text/javascript">

        function rgVoluntary_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (250 > dataHeight) {
                scrollArea.style.height = dataHeight + 20 + "px";
            }
            else {
                scrollArea.style.height = (250 * 0.67) + "px";
            }
        }

        function ucVoluntaryDep(windowID) {
            $find(windowID).show();
            document.getElementById("<%= btnVolDep.ClientID %>").click();
            return false;
        }

        function rgVoluntary_OnBatchEditOpening(sender, args) {
            rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID %>"), '')
        }
        function rcbVoluntaryCoverage_OnClientItemsRequesting(sender, args) {
            args.get_context()["PlnId"] = document.getElementById("<%= hfEnrolCvgPlnPartID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();

        }

        function rcbVoluntaryCoverage_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }
        function rcbVoluntaryCoverage_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("cvgtypcode"));
                }
            }
        }
        function rgVoluntary_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgVoluntary.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            rgVoluntary_OnGridCreated(sender, '')
        }
        function rgVoluntary_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgVoluntary.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }

        function VolInsert_Click(sender) {
            var VoluntaryGrid = $find("<%= rgVoluntary.ClientID %>")

            VoluntaryGrid.get_batchEditingManager().addNewRecord(VoluntaryGrid.get_masterTableView());
            $telerik.findControl(document, "rntbVolVolume").set_value("0");
            return false;
        }

        function VolntarySaveSave_Click(sender) {

            var VoluntaryGrid = $find("<%= rgVoluntary.ClientID %>")
            VoluntaryGrid.get_batchEditingManager().saveChanges(VoluntaryGrid.get_masterTableView());
            return false;
        }
        function ibCancelChanges_OnClientClick(sender) {
            var VoluntaryGrid = $find("<%= rgVoluntary.ClientID %>")

        }
        function RebindGridButton_onClientClick(sender) {
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblVoluntaryLife" runat="server" style="table-layout: fixed">
    <tr>
        <td align="center">
            <telerik:RadGrid ID="rgVoluntary" runat="server" CellSpacing="0" DataSourceID="edsVoluntryDep"
                GridLines="None" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                <ValidationSettings ValidationGroup="vgVoluntary" />
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgVoluntary_OnGridCreated" OnBatchEditOpened="rgVoluntary_OnBatchEditOpened"
                        OnBatchEditClosed="rgVoluntary_OnBatchEditClosed" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="VOL_DEP_CVG_ID" DataSourceID="edsVoluntryDep"
                    CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="Click">
                    <CommandItemSettings AddNewRecordText="Add Voluntary Dependants" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return VolInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Voluntary Dependants"
                                        OnClientClick="return VolInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return VolntarySaveSave_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return VolntarySaveSave_Click(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLN_CVG_ID" DataType="System.Int32" FilterControlAltText="Filter PLN_CVG_ID column"
                            HeaderText="Coverage" SortExpression="PLN_CVG_ID" UniqueName="PLN_CVG_ID">
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbVoluntaryCoverage" runat="server" EmptyMessage="Select"
                                    EnableLoadOnDemand="true" TabIndex="101" AllowCustomText="true" MarkFirstMatch="true"
                                    Filter="StartsWith" Width="100px" OnClientItemsRequesting="rcbVoluntaryCoverage_OnClientItemsRequesting"
                                    OnClientKeyPressing="rcbVoluntaryCoverage_OnClientKeyPressing" OnClientDropDownOpening="rcbVoluntaryCoverage_OnClientDropDownOpening">
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetCoverages">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblVolCvReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvVolCvg" runat="server" ControlToValidate="rcbVoluntaryCoverage"
                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgVoluntary" ErrorMessage="Please select Coverage"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblVolDepCoverage" runat="server" Text='<%# Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="VOL_RELATIONSHIP" FilterControlAltText="Filter VOL_RELATIONSHIP column"
                            HeaderText="Dependant" SortExpression="VOL_RELATIONSHIP" UniqueName="VOL_RELATIONSHIP">
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbDepentent" runat="server" Width="100px" TabIndex="102"
                                    MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" Selected="true" />
                                        <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                    </Items>
                                </telerik:RadComboBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDependent" runat="server" Text='<%# Eval("VOL_RELATIONSHIP") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="VOL_BIRTH_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter VOL_BIRTH_DATE column" HeaderText="Vol Birth Date"
                            SortExpression="VOL_BIRTH_DATE" UniqueName="VOL_BIRTH_DATE">
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadDatePicker ID="radpvolBirthdate" runat="server" MinDate="01-01-1800"
                                    DbSelectedDate='<%# Bind("VOL_BIRTH_DATE") %>' MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="divolBirthdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="103">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDOBReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvVolDOB" runat="server" ControlToValidate="radpvolBirthdate"
                                    Font-Bold="false" Display="Dynamic" ForeColor="Red" ValidationGroup="vgVoluntary"
                                    ErrorMessage="Please enter Birth Date"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblVolBirthDate" runat="server" Text='<%# Eval("VOL_BIRTH_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="VOL_VOLUME" DataType="System.Decimal" FilterControlAltText="Filter VOL_VOLUME column"
                            HeaderText="Vol Volume" SortExpression="VOL_VOLUME" UniqueName="VOL_VOLUME">
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbVolVolume" runat="server" Text='<%# Bind("VOL_VOLUME") %>'
                                    TabIndex="104" Width="90%" NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator=""
                                    EnabledStyle-HorizontalAlign="Right" MaxLength="12">
                                </telerik:RadNumericTextBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblVolume" runat="server" SkinID="NoBold" Text='<%# Eval("VOL_VOLUME","{0:n2}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                            UniqueName="DeleteCommandColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsVoluntryDep" runat="server" ConnectionString="name=EnrollPartyEntities"
                DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="VOLUNTARY_DEP_COVERAGES"
                Include="PLAN_COVERAGE_TYPES.COVERAGE_TYPES" Where="it.PRT_CVG_ID=@PRT_CVG_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfCvgPartId" DbType="Int32" PropertyName="Value"
                        Name="PRT_CVG_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfCvgPartId" DbType="Int32" PropertyName="Value"
                        Name="PRT_CVG_ID" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Button ID="btnVolDep" runat="server" Style="display: none" />
            <asp:HiddenField ID="hfEnrolCvgPlnPartID" runat="server" />
        </td>
    </tr>
</table>
