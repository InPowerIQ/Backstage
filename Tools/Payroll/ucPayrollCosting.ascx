<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollCosting.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollCosting" %>
<asp:HiddenField ID="hfPayInfoIdCosting" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">
        var browserWinHeight;
        function rgCostCenter_OnGridCreated(sender, args) {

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

            var provdecidedHt = browserWinHeight - 320;
            if (provdecidedHt < 50)
                provdecidedHt = 50;
            var scrollArea = $find("<%= rgCostCenter.ClientID %>").GridDataDiv;
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgCostCenter.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgCostCenter.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgCostCenter.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgCostCenter.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgCostCenter.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgCostCenter.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgCostCenter.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdCosting.ClientID %>").value == "") {
                alert("Please select a Group");
                return false;
            }
        }

        function cvProjectInfo_ClientValidationFunction(sender, args) {
            var rtbProjectInfo = $find(sender.id.replace("cvProjectInfo", "rtbProjectInfo"));
            var rcbDayNum = $find(sender.id.replace("cvProjectInfo", "rcbDayNum"));
            if (rtbProjectInfo.get_value().trim() == "" && rcbDayNum.get_value() != "") {
                sender.innerHTML = "<br>" + "Please enter Project";
                rgCostCenter_OnGridCreated($find("<%= rgCostCenter.ClientID %>"), '');
                args.IsValid = false;
                return false;
            }
        
        }

        function cvDayNum_ClientValidationFunction(sender, args) {
            var rtbProjectInfo = $find(sender.id.replace("cvDayNum", "rtbProjectInfo"));
            var rcbDayNum = $find(sender.id.replace("cvDayNum", "rcbDayNum"));
            if (rcbDayNum.get_value() == "" && rtbProjectInfo.get_value().trim() != "") {
                sender.innerHTML = "<br>" + "Please select Day Num";
                rgCostCenter_OnGridCreated($find("<%= rgCostCenter.ClientID %>"), '');
                args.IsValid = false;
                return false;
            }
        }

     </script>
</telerik:RadScriptBlock>
<table id="tblCostCenter" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadGrid ID="rgCostCenter" runat="server" CellSpacing="0" DataSourceID="edsCostCenters"
                AllowSorting="true" GridLines="None" Width="100%" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgCostCenter_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="valCosting" />
                <MasterTableView AutoGenerateColumns="False" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" DataKeyNames="CLIENT_COST_CENTER_ID" DataSourceID="edsCostCenters"
                    CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Costing" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Costing" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Costing" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" width="70px" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        ForeColor="White">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="63px" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        ForeColor="White">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCosting"
                            InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="COST_CENTER_CODE" FilterControlAltText="Filter COST_CENTER_CODE column"
                            HeaderText="Cost Center" SortExpression="COST_CENTER_CODE" UniqueName="COST_CENTER_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCostCenterCode" Width="80%" runat="server" TabIndex="1"
                                    MaxLength="10" Style="text-transform: uppercase" Text='<%# Bind("COST_CENTER_CODE") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvCostCenterCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCostCenterCode" runat="server" ControlToValidate="rtbCostCenterCode"
                                    Display="Dynamic" ErrorMessage="Please enter Cost Center" ForeColor="Red" ValidationGroup="valCosting"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCostCenterCode" runat="server" Text='<%# Eval("COST_CENTER_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDescription" Width="80%" runat="server" TabIndex="2" MaxLength="60"
                                    Style="text-transform: uppercase" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valCosting"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PROJECT_INFO" FilterControlAltText="Filter PROJECT_INFO column"
                            HeaderText="Project Number~Project Location" SortExpression="PROJECT_INFO" UniqueName="PROJECT_INFO"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbProjectInfo" Width="90%" runat="server" TabIndex="3" MaxLength="60"
                                    Style="text-transform: uppercase" Text='<%# Bind("PROJECT_INFO") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:CustomValidator ID="cvProjectInfo" runat="server" ControlToValidate="rtbProjectInfo"
                                ClientValidationFunction="cvProjectInfo_ClientValidationFunction" Display="Dynamic"
                                ValidationGroup="valCosting" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProjectInfo" runat="server" Text='<%# Eval("PROJECT_INFO") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="true"/>
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DAY_NUM" FilterControlAltText="Filter DAY_NUM column"
                            HeaderText="Day Num" SortExpression="DAY_NUM" UniqueName="DAY_NUM" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                             <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDayNumFilter" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DAY_NUM").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbDayNumFilter_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All" runat="server" Value="All" />
                                        <telerik:RadComboBoxItem Text="1-MON" runat="server" Value="1-MON" />
                                        <telerik:RadComboBoxItem Text="2-TUE" runat="server" Value="2-TUE" />
                                        <telerik:RadComboBoxItem Text="3-WED" runat="server" Value="3-WED" />
                                        <telerik:RadComboBoxItem Text="4-THR" runat="server" Value="4-THR" />
                                        <telerik:RadComboBoxItem Text="5-FRI" runat="server" Value="5-FRI" />
                                        <telerik:RadComboBoxItem Text="6-SAT" runat="server" Value="6-SAT" />
                                        <telerik:RadComboBoxItem Text="7-SUN" runat="server" Value="7-SUN" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbDayNum" runat="server">
                                    <script type="text/javascript">
                                        function rcbDayNumFilter_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DAY_NUM", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DAY_NUM", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbDayNum" runat="server" Width="120px" Filter="StartsWith"
                                    HighlightTemplatedItems="true" SelectedValue='<%# Bind("DAY_NUM") %>' MarkFirstMatch="true"
                                    EmptyMessage="select" TabIndex="4" OnClientKeyPressing="OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Select" runat="server" Value="" />
                                        <telerik:RadComboBoxItem Text="1-MON" runat="server" Value="1-MON" />
                                        <telerik:RadComboBoxItem Text="2-TUE" runat="server" Value="2-TUE" />
                                        <telerik:RadComboBoxItem Text="3-WED" runat="server" Value="3-WED" />
                                        <telerik:RadComboBoxItem Text="4-THR" runat="server" Value="4-THR" />
                                        <telerik:RadComboBoxItem Text="5-FRI" runat="server" Value="5-FRI" />
                                        <telerik:RadComboBoxItem Text="6-SAT" runat="server" Value="6-SAT" />
                                        <telerik:RadComboBoxItem Text="7-SUN" runat="server" Value="7-SUN" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:CustomValidator ID="cvDayNum" runat="server" ControlToValidate="rcbDayNum"
                                ClientValidationFunction="cvDayNum_ClientValidationFunction" Display="Dynamic"
                                ValidationGroup="valCosting" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDayNum" runat="server" Text='<%# Eval("DAY_NUM") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                    <script type="text/javascript">
                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" TabIndex="5" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="5" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteCosting" ConfirmTextFormatString="Are you sure you want to delete this Cost Center - {0}?"
                            ConfirmTextFields="COST_CENTER_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCostCenters" runat="server" DefaultContainerName="PayCostingShiftEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_COST_CENTERS" OrderBy="it.COST_CENTER_CODE">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdCosting" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
