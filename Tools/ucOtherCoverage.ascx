<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOtherCoverage.ascx.vb"
    Inherits="Tools_ucOtherCoverage" %>
<asp:HiddenField ID="hfOtherCvgID" runat="server" />
<telerik:RadScriptBlock ID="rsbOthCvg" runat="server">
    <script language="javascript" type="text/javascript">

        var OthCvgCount;
        var othCvgAlignment;



        function rgOtherCoverage_OnGridCreated(sender, args) {
            if (sender != null) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var compareHt = window.innerHeight;
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 20 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.67) + "px";
                }
            }

        }

        function OtherCoverageInsert_Click(sender) {
            var OtherCoverageGrid = $find("<%= rgOtherCoverage.ClientID %>")
            var OtherCoveragePtyID = document.getElementById("<%= hfOtherCvgID.ClientID %>").value;
            if (OtherCoveragePtyID == "") {
                alert("Please select a Party or save if this is a new Party");
            }
            else {
                OtherCoverageGrid.get_batchEditingManager().addNewRecord(OtherCoverageGrid.get_masterTableView());
            }
            return false;
        }

        function rgOtherCoverage_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "PRIMARY_FLAG") {
                if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                    var element = document.createElement("input");
                    element.setAttribute("type", "checkbox");
                    element.setAttribute("disabled", "true");
                    element.style.textAlign = "center";
                    args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                    args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";

                }
            }

            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find("<%= rgOtherCoverage.ClientID %>").get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgOtherCoverage.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgOtherCoverage.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "OtherCvgDeletecolumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            if ($telerik.findElement(args.get_cell(), "divOthCvg") != null) {

                if (sender.MasterTableView._dataItems.length == 1 && othCvgAlignment != 1) {
                    OthCvgCount = 1;
                }
                else {
                    OthCvgCount = 2;
                }

                if (OthCvgCount == 1) {
                    $telerik.findElement(args.get_cell(), "divOthCvg").style.padding = "3.5px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divOthCvg").style.padding = "1px 1px 1px 1px";
                }

            }

            if ($telerik.findElement(args.get_cell(), "divCvgType") != null) {

                if (sender.MasterTableView._dataItems.length == 1 && othCvgAlignment != 1) {
                    OthCvgCount = 1;
                }
                else {
                    OthCvgCount = 2;
                }

                if (OthCvgCount == 1) {
                    $telerik.findElement(args.get_cell(), "divCvgType").style.padding = "12px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divCvgType").style.padding = "1px 1px 1px 1px";
                }

            }
        }

        function rgOtherCoverage_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgOtherCoverage.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgOtherCoverage.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgOtherCoverage.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "OtherCvgDeletecolumn").style.visibility = "";
                    else
                        break;
                }

            }

            if ($find("<%= rgOtherCoverage.ClientID %>").get_masterTableView().get_dataItems().length == 1) {
                othCvgAlignment = 1;
            }
        }

        function rcbCvgType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbPlanTyp_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function ibSaveChanges_OnClientClick(sender) {
            var OthCvgGrid = $find("<%= rgOtherCoverage.ClientID %>");
            OthCvgGrid.get_batchEditingManager().saveChanges(OthCvgGrid.get_masterTableView());
            return false;
        }


        function ibCancelChanges_OnClientClick(sender) {
            var OthCvgGrid = $find("<%= rgOtherCoverage.ClientID %>");
            OthCvgGrid.get_batchEditingManager().cancelChanges(OthCvgGrid.get_masterTableView());
            return false;
        }


        function lnkOthCvgFilter_OnClientClick(sender) {
            var OthCvgGrid = $find("<%= rgOtherCoverage.ClientID %>");
            var OthCvgChanges = OthCvgGrid.get_batchEditingManager().hasChanges(OthCvgGrid.get_masterTableView());

            if (OthCvgChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }


        function RebindGridButton_onClientClick() {
            var OthCvgGrid = $find("<%= rgOtherCoverage.ClientID %>");
            var OthCvgChanges = OthCvgGrid.get_batchEditingManager().hasChanges(OthCvgGrid.get_masterTableView());

            if (OthCvgChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }


        function rgOtherCoverage_OnCommand(sender, args) {
            var OtherCoverageChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (OtherCoverageChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }


    </script>
</telerik:RadScriptBlock>
<table id="tblOtherCvg" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgOtherCoverage" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AutoGenerateColumns="False"
                DataSourceID="edsOtherCoverage" AllowSorting="True" Width="100%">
                <ValidationSettings ValidationGroup="vgOtherCoverage" />
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgOtherCoverage_OnGridCreated" OnBatchEditClosed="rgOtherCoverage_OnBatchEditClosed"
                        OnBatchEditOpened="rgOtherCoverage_OnBatchEditOpened" OnCommand="rgOtherCoverage_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView CommandItemDisplay="Top" DataKeyNames="POC_ID" DataSourceID="edsOtherCoverage"
                    ClientDataKeyNames="PLN_TYP_ID" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="Click" AllowMultiColumnSorting="True">
                    <CommandItemSettings AddNewRecordText="Add Other Coverage" RefreshText="" />
                    <CommandItemTemplate>
                        <table runat="server" width="100%" style="white-space: nowrap">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return OtherCoverageInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Coverages" OnClientClick="return OtherCoverageInsert_Click(this);"></asp:LinkButton>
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
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 70px" align="right">
                                    <asp:LinkButton ID="lnkOthCvgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkOthCvgFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px">
                                    <asp:LinkButton ID="lnkOthCvgFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkOthCvgFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 20px">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="OTHER_COVERAGE_TYPE" FilterControlAltText="Filter OTHER_COVERAGE_TYPE column"
                            HeaderText="Coverage Type" SortExpression="OTHER_COVERAGE_TYPE" UniqueName="OTHER_COVERAGE_TYPE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                            <EditItemTemplate>
                                <div id="divCvgType" runat="server" style="table-layout: fixed">
                                    <telerik:RadComboBox ID="rcbCvgType" runat="server" EmptyMessage="Select" Width="85%"
                                        MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="51" Filter="StartsWith"
                                        OnClientKeyPressing="rcbCvgType_OnClientKeyPressing" DropDownWidth="200px">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Other Insurance Carrier" Value="OTHER" />
                                            <telerik:RadComboBoxItem Text="Medicare" Value="MEDICARE" />
                                            <telerik:RadComboBoxItem Text="Continuous Coverage Certificate" Value="CCC" />
                                            <telerik:RadComboBoxItem Text="Attenstation/ Student" Value="STUDENT" />
                                            <telerik:RadComboBoxItem Text="Original Coverage" Value="ORIG_CVG" />
                                            <telerik:RadComboBoxItem Text="Disability" Value="DISABILITY" />
                                            <telerik:RadComboBoxItem Text="Late Entrant" Value="LATE_ENTRY" />
                                            <telerik:RadComboBoxItem Text="Entitled to Part A" Value="MEDICARE_A" />
                                            <telerik:RadComboBoxItem Text="Entitled to Part B" Value="MEDICARE_B" />
                                            <telerik:RadComboBoxItem Text="End Stage Renal Disease" Value="ESRD" />
                                            <telerik:RadComboBoxItem Text="Special Enrollment" Value="SPEC_ENROL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvCvgType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCvgType" runat="server" ControlToValidate="rcbCvgType"
                                        ErrorMessage="Please select Coverage Type" ForeColor="Red" Display="Dynamic"
                                        ValidationGroup="vgOtherCoverage"></asp:RequiredFieldValidator>
                                </div>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCvgType" runat="server" SkinID="NoBold" Text='<%# IIf(Eval("OTHER_COVERAGE_TYPE")="OTHER","Other Insurance Carrier",IIf(Eval("OTHER_COVERAGE_TYPE")="MEDICARE","Medicare", IIf(Eval("OTHER_COVERAGE_TYPE")="CCC","Continuous Coverage Certificate", IIf(Eval("OTHER_COVERAGE_TYPE")="STUDENT","Attenstation/ Student" , IIf(Eval("OTHER_COVERAGE_TYPE")="ORIG_CVG","Original Coverage" , IIf(Eval("OTHER_COVERAGE_TYPE")="DISABILITY","Disability" , IIf(Eval("OTHER_COVERAGE_TYPE")="LATE_ENTRY","Late Entrant" , IIf(Eval("OTHER_COVERAGE_TYPE")="MEDICARE_A","Entitled to Part A" , IIf(Eval("OTHER_COVERAGE_TYPE")="MEDICARE_B","Entitled to Part B" , IIf(Eval("OTHER_COVERAGE_TYPE")="ESRD","End Stage Renal Disease","Special Enrollment")))))))))) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="190px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLAN_TYPES.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column"
                            HeaderText="Plan Type" SortExpression="PLAN_TYPES.PLN_TYP_CODE" UniqueName="PLAN_TYPES.PLN_TYP_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbPlanTyp" runat="server" DropDownWidth="130px" EmptyMessage="Select"
                                    OnClientKeyPressing="rcbPlanTyp_OnClientKeyPressing" Filter="StartsWith" TabIndex="52"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Width="80%">
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPlnTyp" runat="server" SkinID="NoBold" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PRIMARY_FLAG" FilterControlAltText="Filter PRIMARY_FLAG column"
                            HeaderText="Primary?" SortExpression="PRIMARY_FLAG" UniqueName="PRIMARY_FLAG"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbPrimary" runat="server" TabIndex="53" Checked='<%# IIF(Eval("PRIMARY_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="cbPrimary" runat="server" TabIndex="53" />
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbPrimary" runat="server" Enabled="false" Checked='<%# IIF(Eval("PRIMARY_FLAG")="Y","True","False") %>' />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <div id="divOthCvg" runat="server" style="table-layout: fixed">
                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="85%" Culture="en-US"
                                        MaxDate="01-01-3000" MinDate="01-01-1800" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="54">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                        ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgOtherCoverage"></asp:RequiredFieldValidator>
                                </div>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="85%" Culture="en-US"
                                    MaxDate="01-01-3000" MinDate="01-01-1800" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                    <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="55">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                            HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="90%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbComment" runat="server" TabIndex="56" Style="text-transform: uppercase"
                                    MaxLength="80" Resize="None" Text='<%# Bind("COMMENTS") %>' Width="90%">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblComment" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="280px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="280px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter OtherCvgDeletecolumn column"
                            UniqueName="OtherCvgDeletecolumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <BatchEditingSettings EditType="Row"></BatchEditingSettings>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr align="center">
        <td>
            <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
            <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsOtherCoverage" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="PARTY_OTHER_COVERAGES"
    Include="PLAN_TYPES" OrderBy="it.OTHER_COVERAGE_TYPE">
    <InsertParameters>
        <asp:ControlParameter ControlID="hfOtherCvgID" PropertyName="Value" DbType="Int32"
            Name="PTY_ID" />
        <asp:Parameter Name="PRIMARY_FLAG" DbType="String" />
    </InsertParameters>
    <UpdateParameters>
        <asp:Parameter Name="PRIMARY_FLAG" DbType="String" />
    </UpdateParameters>
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsPlanType" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE">
</asp:EntityDataSource>
