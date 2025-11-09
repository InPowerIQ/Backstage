<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollOptionalReporting.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollOptionalReporting" %>
<asp:HiddenField ID="hfPayInfoIdOR" runat="server" />
<asp:HiddenField ID="hfOpReprtSaveChanges" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">

        var AllowRowSelect = "Y";
        var OptSelectedIndex;
        var browserWinHeight;

        function AddNewButton_OnClientClick(sender) {
            if (document.getElementById("<%= hfPayInfoIdOR.ClientID %>").value == "") {
                alert("Please select a Group");
                return false;
            }
            if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID %>").value == "yes") {
                alert("Please Save or Cancel the changes");
                return false;
            }
        }

        function rgOptionalReportingInitInsertButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdOR.ClientID %>").value == "") {
                alert("Please select a Group");
                return false;
            }
            if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID %>").value == "yes") {
                alert("Please Save or Cancel the changes");
                return false;
            }
        }

        function rgSelectionListAddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID%>").value == "yes") {
                alert("Please Save or Cancel changes");
                return false;
            }
            if ($find("<%= rgOptionalReporting.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Optional Reporting.");
                return false;
            }
        }

        function rgSelectionListInitInsertButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID%>").value == "yes") {
                alert("Please Save or Cancel changes");
                return false;
            }
            if ($find("<%= rgOptionalReporting.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please add Optional Reporting.");
                return false;
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function OptionalReport_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                OptSelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgSelectionList_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID%>").value == "yes") {
                    alert("Please Save or Cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[OptSelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgOptionalReporting_OnGridCreated(sender, args) {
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

            var provdecidedHt = (browserWinHeight - 320) * 0.45;
            var scrollArea = $find("<%= rgOptionalReporting.ClientID %>").GridDataDiv;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgOptionalReporting.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgOptionalReporting.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgOptionalReporting.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgOptionalReporting.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgOptionalReporting.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("<%= rgOptionalReporting.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgOptionalReporting.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgSelectionList_OnGridCreated(sender, args) {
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

            var provdecidedHt = (browserWinHeight - 320) * 0.45;
            var scrollArea = $find("<%= rgSelectionList.ClientID %>").GridDataDiv;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgSelectionList.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgSelectionList.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgSelectionList.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgSelectionList.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgSelectionList.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("<%= rgSelectionList.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgSelectionList.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgOptionalReporting_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("valOptionalReporting")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
        }

        function rgSelectionList_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfOpReprtSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("valSelectionList")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
        }
              
    </script>
</telerik:RadScriptBlock>
<table id="tblOptionalReporting" runat="server">
    <tr>
        <td>
            <table width="100%" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgOptionalReporting" runat="server" DataSourceID="edsClientCustomPayFields"
                                        AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="80%"
                                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                        AllowFilteringByColumn="false">
                                        <ClientSettings EnablePostBackOnRowClick="true">
                                            <ClientEvents OnGridCreated="rgOptionalReporting_OnGridCreated" OnCommand="rgOptionalReporting_OnCommand"
                                                OnRowClick="OptionalReport_OnRowClick" OnRowSelecting="rgSelectionList_OnRowSelecting" />
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        </ClientSettings>
                                        <ValidationSettings ValidationGroup="valOptionalReporting" />
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CUST_PAY_FLD_ID" DataSourceID="edsClientCustomPayFields"
                                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                            <CommandItemTemplate>
                                                <table id="tblCommandtemplate" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                CommandName="InitInsert" ToolTip="Add Optional Reporting" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Optional Reporting"
                                                                ForeColor="White" CommandName="InitInsert" ToolTip="Add Optional Reporting" OnClientClick="return rgOptionalReportingInitInsertButton_OnClientClick(this);"></asp:LinkButton>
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
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditOptionalReporting">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="CUST_PAY_FLD_COLUMN_NAME" FilterControlAltText="Filter CUST_PAY_FLD_COLUMN_NAME column"
                                                    SortExpression="CUST_PAY_FLD_COLUMN_NAME" UniqueName="CUST_PAY_FLD_COLUMN_NAME"
                                                    FilterControlWidth="70%" HeaderText="Column Name" AutoPostBackOnFilter="True"
                                                    CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbCustPayFldColumnName" runat="server" Text='<%# Bind("CUST_PAY_FLD_COLUMN_NAME") %>'
                                                            TabIndex="1" MaxLength="40" Width="85%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvCustPayFldColumnName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvCustPayFldColumnName" runat="server" ControlToValidate="rtbCustPayFldColumnName"
                                                            ErrorMessage="Please enter Column Name" Display="Dynamic" ForeColor="Red" ValidationGroup="valOptionalReporting"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCustPayFldColumnName" runat="server" Text='<%# Eval("CUST_PAY_FLD_COLUMN_NAME") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CUST_PAY_FLD_NAME" FilterControlAltText="Filter CUST_PAY_FLD_NAME column"
                                                    HeaderText="Field Name" SortExpression="CUST_PAY_FLD_NAME" UniqueName="CUST_PAY_FLD_NAME"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbCustPayFldName" Width="85%" runat="server" Text='<%# Bind("CUST_PAY_FLD_NAME") %>'
                                                            TabIndex="2" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvCustPayFldName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvCustPayFldName" runat="server" ControlToValidate="rtbCustPayFldName"
                                                            ErrorMessage="Please enter Field Name" Display="Dynamic" ForeColor="Red" ValidationGroup="valOptionalReporting"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCustPayFldName" runat="server" Text='<%# Eval("CUST_PAY_FLD_NAME") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CUST_PAY_FLD_TYPE" FilterControlAltText="Filter CUST_PAY_FLD_TYPE column"
                                                    HeaderText="Field Type" SortExpression="CUST_PAY_FLD_TYPE" UniqueName="CUST_PAY_FLD_TYPE"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rCBCustPayFldType" runat="server" DropDownWidth="100px"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            TabIndex="3" Width="85%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CUST_PAY_FLD_TYPE").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rCBCustPayFldType_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="DATE" Value="DATE" />
                                                                <telerik:RadComboBoxItem runat="server" Text="NUMBER" Value="NUMBER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="FREETEXT" Value="FREETEXT" />
                                                                <telerik:RadComboBoxItem runat="server" Text="SELECTION" Value="SELECTION" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CURRENCY" Value="CURRENCY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCustPayFldType" runat="server">
                                                            <script type="text/javascript">
                                                                function rCBCustPayFldType_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("CUST_PAY_FLD_TYPE", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("CUST_PAY_FLD_TYPE", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rCBCustPayFldType" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                            TabIndex="3" Width="75%" SelectedValue='<%# Bind("CUST_PAY_FLD_TYPE") %>'>
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="DATE" Value="DATE" />
                                                                <telerik:RadComboBoxItem runat="server" Text="NUMBER" Value="NUMBER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="FREETEXT" Value="FREETEXT" />
                                                                <telerik:RadComboBoxItem runat="server" Text="SELECTION" Value="SELECTION" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CURRENCY" Value="CURRENCY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvCustPayFldType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvCustPayFldType" runat="server" ControlToValidate="rCBCustPayFldType"
                                                            ErrorMessage="Please select a Field Type" Display="Dynamic" ForeColor="Red" ValidationGroup="valOptionalReporting"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCustPayFldType" runat="server" Text='<%# Eval("CUST_PAY_FLD_TYPE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_ORDER column"
                                                    HeaderText="Display Seq" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rtbDisplayOrder" runat="server" Text='<%# Bind("DISPLAY_ORDER") %>'
                                                            TabIndex="4" NumberFormat-GroupSeparator="" NumberFormat-AllowRounding="false"
                                                            NumberFormat-DecimalDigits="0" Width="80%" Style="text-align: right;" MaxLength="4"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvDisplayOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvDisplayOrder" runat="server" ControlToValidate="rtbDisplayOrder"
                                                            ErrorMessage="Please enter Display Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="valOptionalReporting"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDisplayOrder" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="13%" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="13%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                    HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="90%"
                                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbOptionalActiveDraft" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbOptionalActiveDraft_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbOptionalActiveDraft" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbOptionalActiveDraft_OnClientSelectedIndexChanged(sender, args) {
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
                                                        <asp:CheckBox ID="chkOptionalActiveDraft" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                            TabIndex="5" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkOptionalActiveDraft" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="chkOptionalActiveDraft" runat="server" Checked="true" TabIndex="5" />
                                                    </InsertItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                    UniqueName="DeleteOptionalReporting" ConfirmTextFormatString="Are you sure you want to delete this Column Name - {0}?"
                                                    ConfirmTextFields="CUST_PAY_FLD_COLUMN_NAME">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsClientCustomPayFields" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="CLIENT_CUSTOM_PAY_FIELDS" OrderBy="it.DISPLAY_ORDER">
                                        <InsertParameters>
                                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                            <asp:ControlParameter ControlID="hfPayInfoIdOR" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                                PropertyName="Value" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                            <asp:ControlParameter ControlID="hfPayInfoIdOR" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                                PropertyName="Value" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgSelectionList" runat="server" DataSourceID="edsCustomPayFieldSelList"
                                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                        AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="40%"
                                        AllowFilteringByColumn="false">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnGridCreated="rgSelectionList_OnGridCreated" OnCommand="rgSelectionList_OnCommand"
                                                OnRowClick="OptionalReport_OnRowClick" OnRowSelecting="rgSelectionList_OnRowSelecting" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        </ClientSettings>
                                        <ValidationSettings ValidationGroup="valSelectionList" />
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CUST_PAY_SEL_LIST_ID"
                                            AllowMultiColumnSorting="true" EditMode="InPlace" DataSourceID="edsCustomPayFieldSelList"
                                            CommandItemDisplay="Top">
                                            <CommandItemTemplate>
                                                <table id="tblCommandtemplate" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                CommandName="InitInsert" ToolTip="Add Selection List" OnClientClick="return rgSelectionListAddNewButton_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap">
                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Selection List" ForeColor="White"
                                                                CommandName="InitInsert" ToolTip="Add Selection List" OnClientClick="return rgSelectionListInitInsertButton_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="white-space: nowrap;" align="right" width="70px">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td style="white-space: nowrap;" align="right" width="63px">
                                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                CommandName="ShowFilter">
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
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSelectionList">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="SEL_LIST_VALUE" FilterControlAltText="Filter SEL_LIST_VALUE column"
                                                    HeaderText="List Value" SortExpression="SEL_LIST_VALUE" UniqueName="SEL_LIST_VALUE"
                                                    FilterControlWidth="90%" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                                    CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbSetListValue" runat="server" Text='<%# Bind("SEL_LIST_VALUE") %>'
                                                            MaxLength="60" TabIndex="1" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvSetListValue" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvSetListValue" runat="server" ControlToValidate="rtbSetListValue"
                                                            ErrorMessage="Please enter List Value" Display="Dynamic" ForeColor="Red" ValidationGroup="valSelectionList"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSetListValue" runat="server" Text='<%# Eval("SEL_LIST_VALUE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                    UniqueName="DeleteSelectionList" ConfirmTextFormatString="Are you sure you want to delete this List Value - {0}?"
                                                    ConfirmTextFields="SEL_LIST_VALUE">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsCustomPayFieldSelList" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="CUSTOM_PAY_FIELD_SEL_LIST" OrderBy="it.SEL_LIST_VALUE">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="rgOptionalReporting" Name="CUST_PAY_FLD_ID" DbType="Int32"
                                                PropertyName="SelectedValue" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:ControlParameter ControlID="rgOptionalReporting" Name="CUST_PAY_FLD_ID" DbType="Int32"
                                                PropertyName="SelectedValue" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
