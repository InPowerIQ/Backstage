<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAddress.ascx.vb" Inherits="Tools_ucAddress" %>
<telerik:RadAjaxManagerProxy ID="ramAddress" runat="server">
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbAddress" runat="server">
    <script type="text/javascript">


        function rgAddress_GridCreated(sender, args) {
            var browserWinHeight;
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
            var otherCtrlHt = 135;
            var decideHt = browserWinHeight - otherCtrlHt;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decideHt + "px";
            }

            if ($find("<%= rgAddress.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgAddress.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgAddress_OnCommand(sender, args) {
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgAddress")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAdrInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Reporting Locations changes");
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgAddress")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelUpdate") {
                Page_BlockSubmit = false;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }


        function lnkAddBtn_OnClientClick(sender) {
            if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAdrInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Reporting Locations changes");
                return false;
            }
            else if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "PTY_ID") && (document.getElementById("<%= hfAdrInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Party changes");
                return false;
            }
            else if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAdrContextValue.ClientID %>").value == "")) {
                alert("Please select a Location or save if this is a new Location");
                return false;
            }
            else if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "PTY_ID") && (document.getElementById("<%= hfAdrContextValue.ClientID %>").value == "")) {
                alert("Please select a Party or save if this is a new Party");
                return false;
            }
            else if ((document.getElementById("<%= hfAdrContextId.ClientID %>").value == "BNK_ACC_ID") && (document.getElementById("<%= hfAdrContextValue.ClientID %>").value == "")) {
                alert("Please select a Bank Account or save if this is a new Bank Account");
                return false;
            }
        }

        function rcbAddTypeCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

    </script>
</telerik:RadScriptBlock>
<div>
</div>
<table id="tblAddress" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfAdrContextId" runat="server" />
            <asp:HiddenField ID="hfAdrContextValue" runat="server" />
            <asp:HiddenField ID="hfAdrInitEdit" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgAddress" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True" AllowPaging="false" AllowSorting="True" AutoGenerateColumns="False"
                AllowFilteringByColumn="false" CellSpacing="0" DataSourceID="edsAddress" GridLines="None"
                Width="100%">
                <ClientSettings>
                    <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="3" />
                    <ClientEvents OnGridCreated="rgAddress_GridCreated" OnCommand="rgAddress_OnCommand" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgAddress" />
                <MasterTableView EditMode="InPlace" DataKeyNames="ADD_ID" DataSourceID="edsAddress"
                    AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                    <CommandItemSettings AddNewRecordText="Add Address" />                  
                    <CommandItemTemplate>
                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Address" CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);" />
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Address" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkAdrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkAdrFilter" runat="server" Text="Show Filter" Visible="true"
                                        CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                            CancelText="Cancel" UniqueName="AdrEditCmdClmn">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS_TYPES.ADD_TYPE_CODE" SortExpression="ADDRESS_TYPES.ADD_TYPE_CODE"
                            UniqueName="ADDRESS_TYPES.ADD_TYPE_CODE" HeaderText="Address Type" AllowFiltering="true"
                            FilterControlAltText="Filter ADDRESS_TYPES.ADD_TYPE_CODE column" FilterControlWidth="80%"
                            AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:Label ID="lblAddTypeCode" runat="server" SkinID="NoBold" Text='<%#Eval("ADDRESS_TYPES.ADD_TYPE_CODE")%>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbAddTypeCode" runat="server" DataSourceID="EDSAddressTypes"
                                    OnClientKeyPressing="rcbAddTypeCode_OnClientKeyPressing" MarkFirstMatch="true"
                                    EmptyMessage="Select" TabIndex="101" DataValueField="ADD_TYPE_ID" DataTextField="ADD_TYPE_CODE"
                                    Filter="StartsWith" AppendDataBoundItems="true" DropDownWidth="150px" Width="80%"
                                    SelectedValue='<%# Bind("ADD_TYPE_ID") %>'>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManAddTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAddTypeCode" runat="server" ControlToValidate="rcbAddTypeCode"
                                    ErrorMessage="Please select Address Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="160px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS_1" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1"
                            HeaderText="Address" FilterControlWidth="90%" AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS_1") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAddress1" runat="server" Text='<%# Bind("ADDRESS_1") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="102" Style="text-transform: uppercase"
                                    MaxLength="60" Width="90%">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                    Display="Dynamic" ErrorMessage="Please enter Address" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="260px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS_2" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2"
                            HeaderText="Address 2" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AutoPostBackOnFilter="true" FilterControlWidth="90%">
                            <ItemTemplate>
                                <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("ADDRESS_2") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAddress2" runat="server" Text='<%# Bind("ADDRESS_2") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="103" Style="text-transform: uppercase"
                                    MaxLength="60" Width="90%">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS_3" SortExpression="ADDRESS_3" UniqueName="ADDRESS_3"
                            HeaderText="Address 3" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AutoPostBackOnFilter="true" FilterControlWidth="90%">
                            <ItemTemplate>
                                <asp:Label ID="lblAddress3" runat="server" Text='<%# Eval("ADDRESS_3") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAddress3" runat="server" Text='<%# Bind("ADDRESS_3") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="104" Style="text-transform: uppercase"
                                    MaxLength="60" Width="90%">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CITY" SortExpression="CITY" UniqueName="CITY"
                            HeaderText="City" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' MaxLength="30"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="105" Style="text-transform: uppercase"
                                    Width="80%">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                    Display="Dynamic" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="STATE" SortExpression="STATE" UniqueName="STATE"
                            HeaderText="State" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <ItemTemplate>
                                <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' MaxLength="2"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="106" Style="text-transform: uppercase"
                                    Width="80%">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                    Display="Dynamic" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ZIP" SortExpression="ZIP" UniqueName="ZIP"
                            HeaderText="Zip" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' MaxLength="10"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="107" Width="80%">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                    Display="Dynamic" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" SortExpression="EFFECTIVE_DATE"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" UniqueName="EFFECTIVE_DATE"
                            HeaderText="Eff Date" DataType="System.DateTime" AutoPostBackOnFilter="true"
                            FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpAdrEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput runat="server" TabIndex="108" DisplayDateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAdrEffDate" runat="server" ControlToValidate="rdpAdrEffDate"
                                    Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Active?" UniqueName="ACTIVE_FLAG" DataField="ACTIVE_FLAG"
                            SortExpression="ACTIVE_FLAG" FilterControlWidth="60px" AllowSorting="true" AutoPostBackOnFilter="true">
                            <ItemTemplate>
                                <asp:CheckBox ID="chEditActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chEditActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    TabIndex="109" />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chInsActive" runat="server" Checked="true" TabIndex="109" CausesValidation="true"
                                    Enabled="true" />
                            </InsertItemTemplate>
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbActFlg" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbActFlg_OnClientSelectedIndexChanged" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items> 
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbActFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbActFlg_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" SortExpression="TERMINATION_DATE"
                            FilterControlAltText="Filter TERMINATION_DATE column" UniqueName="TERMINATION_DATE"
                            HeaderText="Term Date" DataType="System.DateTime" AutoPostBackOnFilter="true"
                            FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="No Bold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpAdrTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput runat="server" TabIndex="110" DisplayDateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <br />
                                <asp:CompareValidator ID="cvAdrTermDate" runat="server" ControlToCompare="rdpAdrEffDate"
                                    ErrorMessage="Term date must be <br/> greater than or equal to effective <br/> date"
                                    Display="Dynamic" Operator="GreaterThanEqual" ControlToValidate="rdpAdrTermDate"
                                    ForeColor="Red" ValidationGroup="vgAddress" Type="Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="ADDRESS_TYPES.ADD_TYPE_CODE"
                            Text="Delete" UniqueName="DeleteAddress" ConfirmTextFormatString="Are you sure you want to delete this Address - {0}?">
                            <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsAddress" runat="server" DefaultContainerName="ucAddress"
                AutoSort="true" EnableFlattening="False" EntitySetName="ADDRESSES" EnableDelete="True"
                EnableInsert="True" EnableUpdate="True" Include="ADDRESS_TYPES" OrderBy="">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfAdrContextValue" PropertyName="Value" DbType="Int32" />
                </WhereParameters>
                <InsertParameters>
                    <asp:Parameter Name="ACTIVE_FLAG" Type="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="ACTIVE_FLAG" Type="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="EDSAddressTypes" runat="server" AutoGenerateOrderByClause="false"
                DefaultContainerName="ucAddress" EnableFlattening="False" EntitySetName="ADDRESS_TYPES"
                Select="it.[ADD_TYPE_ID], it.[ADD_TYPE_CODE]" OrderBy="it.ADD_TYPE_CODE">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
