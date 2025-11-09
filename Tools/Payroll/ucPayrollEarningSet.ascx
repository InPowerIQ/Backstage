<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollEarningSet.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollEarningSet" %>
<asp:HiddenField ID="hfPayInfoIdEarnSet" runat="server" />
<asp:HiddenField ID="hfESSaveChanges" runat="server" />
<telerik:RadScriptBlock ID="rsbPayEarningSet" runat="server">
    <script language="javascript" type="text/javascript">

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function AddNewButton_OnClientClick(sender) {
            if (document.getElementById("<%= hfPayInfoIdEarnSet.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfESSaveChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function rgEarningSetDetails_OnClientClick(sender) {
            if (document.getElementById("<%= hfPayInfoIdEarnSet.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfESSaveChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
            else if ($find("<%= rgEarningSets.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Earning Set before adding Earning Set Details.");
                return false;
            }
        }

        var AllowRowSelect = "Y";
        var SelectedIndex;

        function radgrid_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function radgrid_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfESSaveChanges.ClientID%>").value == "yes") {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgEarningSets_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfESSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valEarningSets")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgEarnradgrid_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfESSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valEarningSetDetails")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgEarningSets_OnGridCreated(sender, args) {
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

            browserWinHeight = browserWinHeight - 320;
            var decideHt = browserWinHeight * 0.45;
            var scrollarea = $find("<%= rgEarningSets.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%= rgEarningSets.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollarea != null) {

                if (decideHt > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgEarningSets.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgEarningSets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                }
                else {
                    scrollarea.style.height = decideHt + "px";
                    $find("<%= rgEarningSets.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgEarningSets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgEarningSetDetails_OnGridCreated(sender, args) {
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

            browserWinHeight = browserWinHeight - 320;
            var decideHt = browserWinHeight * 0.45;
            var scrollarea = $find("<%= rgEarningSetDetails.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%= rgEarningSetDetails.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollarea != null) {

                if (decideHt > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgEarningSetDetails.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgEarningSetDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                }
                else {
                    scrollarea.style.height = decideHt + "px";
                    $find("<%= rgEarningSetDetails.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgEarningSetDetails.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function cvPayTimeCodes_ClientValidationFunction(sender, args) {
            var rcbPayTimeCodes = $find(sender.id.replace("cvPayTimeCodes", "rcbPayTimeCodes"));
            var rcbEarningDesc = $find(sender.id.replace("cvPayTimeCodes", "rcbEarningDesc"));
            if ((rcbPayTimeCodes.get_value() != "") && (rcbEarningDesc.get_value() != "")) {
                sender.innerHTML = "Please select either Pay Time Code or Earning Desc";
                rgEarningSets_OnGridCreated($find("<%= rgEarningSetDetails.ClientID %>"), '');
                args.IsValid = false;
                return false;
            }
        }        
      
    </script>
</telerik:RadScriptBlock>
<table id="tblEarningSet" runat="server" style="table-layout: fixed;">
    <tr>
        <td>
            <table width="100%" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgEarningSets" runat="server" DataSourceID="edsCliEarningSet"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="80%" AllowSorting="True"
                            AllowFilteringByColumn="false" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True">
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgEarningSets_OnGridCreated" OnCommand="rgEarningSets_OnCommand"
                                    OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valEarningSets" />
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_EARN_SET_ID"
                                DataSourceID="edsCliEarningSet" AllowMultiColumnSorting="true" EditMode="InPlace">
                                <CommandItemSettings AddNewRecordText="Add Earning Set" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" ToolTip="Add Earning Set" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" ToolTip="Add Earning Set" Text="Add Earning Set"
                                                    ForeColor="White" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEarningSets"
                                        InsertText="Save">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CLI_EAR_SET_CODE" FilterControlAltText="Filter CLI_EAR_SET_CODE column"
                                        HeaderText="Code" SortExpression="CLI_EAR_SET_CODE" UniqueName="CLI_EAR_SET_CODE"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbCliEarSetCode" runat="server" MaxLength="10" TabIndex="1"
                                                Width="80%" Text='<%# Bind("CLI_EAR_SET_CODE") %>' Style="text-transform: uppercase"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvCliEarSetCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvCliEarSetCode" runat="server" ControlToValidate="rtbCliEarSetCode"
                                                ErrorMessage="Please enter Code" Display="Dynamic" ForeColor="Red" ValidationGroup="valEarningSets"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCliEarSetCode" runat="server" Text='<%# Eval("CLI_EAR_SET_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="2"
                                                Width="90%" Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                ErrorMessage="Please enter Description" Display="Dynamic" ForeColor="Red" ValidationGroup="valEarningSets"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteEarningSets" ConfirmTextFormatString="Are you sure you want to delete the Earning Set - {0}?"
                                        ConfirmTextFields="CLI_EAR_SET_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsCliEarningSet" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLI_EARN_SET" OrderBy="it.CLI_EAR_SET_CODE">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdEarnSet" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdEarnSet" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
            <table width="100%" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgEarningSetDetails" runat="server" DataSourceID="edsCliEarnSetDetails"
                            Width="80%" AllowSorting="True" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowFilteringByColumn="false">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgEarningSetDetails_OnGridCreated" OnCommand="rgEarnradgrid_OnCommand"
                                    OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valEarningSetDetails" />
                            <MasterTableView DataSourceID="edsCliEarnSetDetails" AutoGenerateColumns="False"
                                CommandItemDisplay="Top" DataKeyNames="CLI_EARN_SET_DET_ID" EditMode="InPlace"
                                AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add Earning Set Detail" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" ToolTip="Add Earning Set Detail" OnClientClick="return rgEarningSetDetails_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Earning Set Detail"
                                                    ForeColor="White" CommandName="InitInsert" ToolTip="Add Earning Set Detail" OnClientClick="return rgEarningSetDetails_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEarningSetDetails">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        FilterControlAltText="Filter CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC column"
                                        HeaderText="Pay Time Code" SortExpression="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        UniqueName="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbPayTimeCodes" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                SelectedValue='<%# Bind("CLI_PAY_TIME_ID") %>' DataValueField="CLI_PAY_TIME_ID"
                                                HighlightTemplatedItems="true" TabIndex="1" DataSourceID="sdsPayTimeCodes" MarkFirstMatch="true"
                                                AppendDataBoundItems="true" DropDownWidth="240px" Width="165px" Height="250px"
                                                EmptyMessage="Select" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Value="" Text="Select" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <br />
                                            <asp:CustomValidator ID="cvPayTimeCodes" runat="server" ControlToValidate="rcbPayTimeCodes"
                                                ClientValidationFunction="cvPayTimeCodes_ClientValidationFunction" Display="Dynamic"
                                                ValidationGroup="valEarningSetDetails" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeCodes" runat="server" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.CLIENT_EARNING_DESC" FilterControlAltText="Filter CLIENT_EARNINGS.CLIENT_EARNING_DESC column"
                                        HeaderText="Earning Desc" SortExpression="CLIENT_EARNINGS.CLIENT_EARNING_DESC"
                                        UniqueName="CLIENT_EARNINGS.CLIENT_EARNING_DESC" FilterControlWidth="70%" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbEarningDesc" runat="server" DataTextField="CLIENT_EARNING_DESC"
                                                SelectedValue='<%# Bind("CLIENT_EARNING_ID") %>' DataValueField="CLIENT_EARNING_ID"
                                                HighlightTemplatedItems="true" TabIndex="2" DataSourceID="sdsClientsEarnings"
                                                DropDownWidth="650px" Width="200px" MarkFirstMatch="true" EmptyMessage="Select"
                                                Height="250px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrEarningCode" runat="server" Text="Earning Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px;" align="left">
                                                                <asp:Label ID="lblHdrEarningDesc" runat="server" Text="Client Earning Desc"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrEarningDataType" runat="server" Text="Data Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 120px;" align="left">
                                                                <asp:Label ID="lblHdrEarningDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td style="width: 80px;" align="left">
                                                                <asp:Label ID="lblHdrEarningInOut" runat="server" Text="In/out"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td valign="top" style="width: 100px;" align="left">
                                                                <asp:Label ID="lblEarnCode" runat="server" SkinID="NoBold" Text='<%# Eval("EARNING_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 200px;" align="left">
                                                                <asp:Label ID="lblEarningDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNING_DESC") %>'></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 100px;" align="left">
                                                                <asp:Label ID="lblEarningDataType" runat="server" SkinID="NoBold" Text='<%# Eval("DATA_TYPE") %>'></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 120px;" align="left">
                                                                <asp:Label ID="lblEarningDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 80px;" align="left">
                                                                <asp:Label ID="lblEarningInOut" runat="server" SkinID="NoBold" Text='<%# Eval("IN_OUT_EARN_FLAG") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEarningDesc" runat="server" Text='<%# Eval("CLIENT_EARNINGS.CLIENT_EARNING_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="INCL_EXCL_FLAG" FilterControlAltText="Filter INCL_EXCL_FLAG column"
                                        HeaderText="Action?" SortExpression="INCL_EXCL_FLAG" UniqueName="INCL_EXCL_FLAG"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbInclExclFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCL_EXCL_FLAG").CurrentFilterValue %>'
                                                Width="85%" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanged="rcbInclExclFlag_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Exclude" Value="E" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Include" Value="I" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbInclExclFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbInclExclFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("INCL_EXCL_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("INCL_EXCL_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbInclExclFlag" runat="server" SelectedValue='<%# Bind("INCL_EXCL_FLAG") %>'
                                                Width="85%" TabIndex="3" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Exclude" Value="E" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Include" Value="I" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvInclExclFlag" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvInclExclFlag" runat="server" ControlToValidate="rcbInclExclFlag"
                                                ErrorMessage="Please select Action" Display="Dynamic" ForeColor="Red" ValidationGroup="valEarningSetDetails"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblInclExclFlag" runat="server" Text='<%# IIF(EVAL("INCL_EXCL_FLAG")="E","Exclude","Include") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="18%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="18%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        ConfirmTextFormatString="Are you sure you want to delete the Earning Set Detail - {0}?"
                                        UniqueName="DeleteEarningSetDetails" ConfirmTextFields="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsCliEarnSetDetails" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLI_EARN_SET_DETAILS" Include="CLI_EARN_SET,CLIENT_EARNINGS,CLIENT_PAY_TIME_CODES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgEarningSets" DbType="Int32" Name="CLI_EARN_SET_ID"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="rgEarningSets" DbType="Int32" Name="CLI_EARN_SET_ID"
                                    PropertyName="SelectedValue" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsPayTimeCodes" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT CLIENT_PAY_TIME_DESC
                                                            , CLI_PAY_TIME_ID                                                                                    
                                                      FROM 
                                                            client_pay_time_codes_view cptcv
                                                      WHERE
                                                           cptcv.CLIENT_PAY_INFO_ID=:P_CLIENT_PAY_INFO_ID
                                                      ORDER BY
                                                           CLIENT_PAY_TIME_DESC">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdEarnSet" Name="P_CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsClientsEarnings" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT earning_code
                                                            , client_earning_id
                                                            , client_pay_info_id
                                                            , client_earning_desc
                                                            , data_type
                                                            , description
                                                            , in_out_earn_flag                                                                        
                                                      FROM 
                                                            client_earnings_view
                                                      WHERE
                                                           client_pay_info_id=:P_CLIENT_PAY_INFO_ID
                                                      ORDER BY
                                                           earning_code">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdEarnSet" Name="P_CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
