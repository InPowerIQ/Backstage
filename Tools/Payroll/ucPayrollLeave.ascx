<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollLeave.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollLeave" %>
<asp:HiddenField ID="hfPayInfoIdLeave" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">
        var AllowRowSelect = "Y";
        var SelectedIndex;
        var browserWinHeight;

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdLeave.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
        }
        function rgLeave_OnGridCreated(sender, args) {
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
            browserWinHeight = (browserWinHeight - 280);
            var scrollArea = $find("<%= rgLeave.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.2;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgLeave.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgLeave.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgLeave.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgLeave.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgLeave.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgLeave.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgLeave.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgLeaveAccrual_OnGridCreated(sender, args) {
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
            browserWinHeight = (browserWinHeight - 280);
            var scrollArea = $find("<%= rgLeaveAccrual.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.2;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgLeaveAccrual.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgLeaveAccrual.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgLeaveAccrual.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgLeaveAccrual.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgLeaveAccrual.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgLeaveAccrual.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgLeaveAccrual.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgAccrueFor_OnGridCreated(sender, args) {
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
            browserWinHeight = (browserWinHeight - 280);
            var scrollArea = $find("<%= rgAccrueFor.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.2;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgAccrueFor.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgAccrueFor.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgAccrueFor.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgAccrueFor.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgAccrueFor.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgAccrueFor.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgAccrueFor.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }
        function rgAccrualTiers_OnGridCreated(sender, args) {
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
            browserWinHeight = (browserWinHeight - 280);
            var scrollArea = $find("<%= rgAccrualTiers.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.2;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgAccrualTiers.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgAccrualTiers.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgAccrualTiers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgAccrualTiers.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgAccrualTiers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgAccrualTiers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgAccrualTiers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function LeaveAccrualInsert_OnClientClick(sender) {
            if ($find("<%= rgLeave.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Leave before adding Leave Accrual");
                return false;
            }
            if ((document.getElementById("<%= hfLeaveSaveChanges.ClientID %>").value == "yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }


        function rgLeave_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfLeaveSaveChanges.ClientID %>").value == "yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgLeave")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function Leaveinsert_OnClientClick(sender, args) {
            if ((document.getElementById("<%= hfLeaveSaveChanges.ClientID %>").value == "yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function rgLeaveAccrual_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {

                if ((document.getElementById("<%= hfLeaveSaveChanges.ClientID %>").value == "yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgLeaveAccrual")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {

                Page_BlockSubmit = false;
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rgAccrueFor_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {

                if ((document.getElementById("<%= hfLeaveSaveChanges.clientID %>").value == "yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgAccurFor")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function AccurForInsert_OnClientClick(sender) {
            if ($find("<%= rgLeaveAccrual.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Leave Accrual before adding Accrue For");
                return false;
            }
            if ((document.getElementById("<%= hfLeaveSaveChanges.clientID %>").value == "yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }


        function rgAccrualTiers_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {

                if ((document.getElementById("<%= hfLeaveSaveChanges.clientID %>").value == "yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgAccuralTiers")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function AccrualTiersInsert_OnClientClick(sender, args) {
            if ($find("<%= rgLeaveAccrual.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Leave Accrual before adding Accrual Tier");
                return false;
            }
            if ((document.getElementById("<%= hfLeaveSaveChanges.clientID %>").value == "yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function rgPayLeave_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgPayLeave_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if ((document.getElementById("<%= hfLeaveSaveChanges.clientID %>").value == "yes")) {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                args.set_cancel(true);
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblLeave" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgLeave" runat="server" DataSourceID="edsLeaveAccrualClasses"
                AllowSorting="true" Width="70%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True" AllowFilteringByColumn="false">
                <ValidationSettings ValidationGroup="vgLeave" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgLeave_OnGridCreated" OnRowClick="rgPayLeave_OnRowClick"
                        OnRowSelecting="rgPayLeave_OnRowSelecting" OnCommand="rgLeave_OnCommand" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                </ClientSettings>
                <MasterTableView DataSourceID="edsLeaveAccrualClasses" DataKeyNames="LEAVE_ACCR_CLS_ID"
                    AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="Top"
                    EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Leave" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Leave" CommandName="InitInsert" OnClientClick="return Leaveinsert_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Leave" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return Leaveinsert_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditLeave">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="LEAVE_ACCR_CODE" FilterControlAltText="Filter LEAVE_ACCR_CODE column"
                            FilterControlWidth="70%" HeaderText="Leave Class" SortExpression="LEAVE_ACCR_CODE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="LEAVE_ACCR_CODE">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbLeaveAccrCode" runat="server" Text='<%# Bind("LEAVE_ACCR_CODE") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10" TabIndex="1" Width="90%"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvLeaveAccrCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvLeaveAccrCode" runat="server" ControlToValidate="rtbLeaveAccrCode"
                                    ErrorMessage="Please enter Leave Class" Display="Dynamic" ForeColor="Red" ValidationGroup="vgLeave"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblLeaveAccrCode" runat="server" Text='<%# Eval("LEAVE_ACCR_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            FilterControlWidth="70%" HeaderText="Description" SortExpression="DESCRIPTION"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbLeaveDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="2" Width="90%"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvLeaveDes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvLeaveDes" runat="server" ControlToValidate="rtbLeaveDescription"
                                    ErrorMessage="Please enter Description" Display="Dynamic" ForeColor="Red" ValidationGroup="vgLeave"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="rtbLeaveDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true">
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
                                <asp:CheckBox ID="chkActive" runat="server" TabIndex="3" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="3" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            ConfirmTextFields="LEAVE_ACCR_CODE" ConfirmTextFormatString="Are you sure you want to delete this Leave Class - {0}?"
                            UniqueName="DeleteLeave">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsLeaveAccrualClasses" runat="server" DefaultContainerName="PayLeaveEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="LEAVE_ACCRUAL_CLASSES" OrderBy="it.LEAVE_ACCR_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgLeaveAccrual" runat="server" DataSourceID="edsLeaveAccrual"
                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%"
                AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AllowFilteringByColumn="false">
                <ValidationSettings ValidationGroup="vgLeaveAccrual" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgLeaveAccrual_OnGridCreated" OnRowClick="rgPayLeave_OnRowClick"
                        OnCommand="rgLeaveAccrual_OnCommand" OnRowSelecting="rgPayLeave_OnRowSelecting" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLIENT_LEAVE_INFO_ID,CLI_PAY_TIME_ID, CARRYOVER_CLI_PAY_TIME_ID"
                    AllowMultiColumnSorting="true" DataSourceID="edsLeaveAccrual" EditMode="InPlace" TableLayout="Fixed">
                    <CommandItemSettings AddNewRecordText="Add Leave Accrual" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Leave Accrual" CommandName="InitInsert" OnClientClick="return LeaveAccrualInsert_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Leave Accrual" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return LeaveAccrualInsert_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditLeaveAccrual">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CLI_PAY_TIME_ID" FilterControlAltText="Filter CLI_PAY_TIME_ID column"
                            HeaderText="Leave Type" SortExpression="CLI_PAY_TIME_ID" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" UniqueName="CLI_PAY_TIME_ID" AllowFiltering="false">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbLeaveType" runat="server" DataTextField="leave_type"
                                    TabIndex="301" MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith"
                                    OnClientKeyPressing="OnClientKeyPressing" DataValueField="cli_pay_time_id" Width="80%"
                                    DataSourceID="sdsLeaveType" EmptyMessage="Select">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblLeaveypReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvLeaveType" runat="server" Display="Dynamic" ErrorMessage="Please select Leave Type"
                                    ForeColor="Red" ControlToValidate="rcbLeaveType" ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClientLeaveType" runat="server" SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACCRUAL_TYPE" FilterControlAltText="Filter ACCRUAL_TYPE column"
                            FilterControlWidth="70%" HeaderText="Accrual Type" SortExpression="ACCRUAL_TYPE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="ACCRUAL_TYPE">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbAccrualType" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACCRUAL_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbAccrualType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="PAY_PERIOD" Value="PAY_PERIOD" />
                                        <telerik:RadComboBoxItem runat="server" Text="PER_HOUR" Value="PER_HOUR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNUAL" Value="ANNUAL" />
                                        <telerik:RadComboBoxItem runat="server" Text="SEMI_ANNUAL" Value="SEMI_ANNUAL" />
                                        <telerik:RadComboBoxItem runat="server" Text="MONTHLY" Value="MONTHLY" />
                                        <telerik:RadComboBoxItem runat="server" Text="QUARTERLY" Value="QUARTERLY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbAccrualType" runat="server">
                                    <script type="text/javascript">
                                        function rcbAccrualType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("ACCRUAL_TYPE", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("ACCRUAL_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbAccrualType" runat="server" SelectedValue='<%# Bind("ACCRUAL_TYPE") %>'
                                    MarkFirstMatch="true"   OnClientKeyPressing="OnClientKeyPressing"
                                    DropDownWidth="150px" EmptyMessage="Select" TabIndex="302" Width="90%">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="PAY_PERIOD" Value="PAY_PERIOD" />
                                        <telerik:RadComboBoxItem runat="server" Text="PER_HOUR" Value="PER_HOUR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNUAL" Value="ANNUAL" />
                                        <telerik:RadComboBoxItem runat="server" Text="SEMI_ANNUAL" Value="SEMI_ANNUAL" />
                                        <telerik:RadComboBoxItem runat="server" Text="MONTHLY" Value="MONTHLY" />
                                        <telerik:RadComboBoxItem runat="server" Text="QUARTERLY" Value="QUARTERLY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblAccTypReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAccrualType" runat="server" Display="Dynamic"
                                    ErrorMessage="Please select Accrual Type" ForeColor="Red" ControlToValidate="rcbAccrualType"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccrualType" runat="server" Text='<%# Eval("ACCRUAL_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            FilterControlWidth="70%" HeaderText="Description" SortExpression="DESCRIPTION"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="DESCRIPTION">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAccrualTypeDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                    MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="303" Width="90%"
                                    Style="text-transform: uppercase;">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDescReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" Display="Dynamic"
                                    ErrorMessage="Please enter Description" ForeColor="Red" ControlToValidate="rtbAccrualTypeDescription"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccrualTypeDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="YTD_TYPE" FilterControlAltText="Filter YTD_TYPE column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                            HeaderText="YTD Type" SortExpression="YTD_TYPE" UniqueName="YTD_TYPE">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbYTDType" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("YTD_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbYTDType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                     MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="CALENDAR" Value="CALENDAR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNIVERSARY" Value="ANNIVERSARY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbYTDType" runat="server">
                                    <script type="text/javascript">
                                        function rcbYTDType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("YTD_TYPE", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("YTD_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbYTDType" runat="server" Text='<%# Bind("YTD_TYPE") %>'
                                    MarkFirstMatch="true"  OnClientKeyPressing="OnClientKeyPressing"
                                    EmptyMessage="Select" TabIndex="304" Width="90%">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CALENDAR" Value="CALENDAR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNIVERSARY" Value="ANNIVERSARY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblYTDType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvYTDType" runat="server" Display="Dynamic" ErrorMessage="Please select YTD Type"
                                    ForeColor="Red" ControlToValidate="rcbYTDType" ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblYTDType" runat="server" Text='<%# Eval("YTD_TYPE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACCRUAL_WAITING_PERIOD_DAYS" DataType="System.Int32"
                            FilterControlWidth="70%" FilterControlAltText="Filter ACCRUAL_WAITING_PERIOD_DAYS column"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Wait Period"
                            SortExpression="ACCRUAL_WAITING_PERIOD_DAYS" UniqueName="ACCRUAL_WAITING_PERIOD_DAYS">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbAccrualWaitingPeriodDays" runat="server" Text='<%# Bind("ACCRUAL_WAITING_PERIOD_DAYS") %>'
                                    MaxLength="4" TabIndex="305" Width="85%" NumberFormat-DecimalDigits="0"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblAccWritigReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAccWaitingDay" runat="server" Display="Dynamic"
                                    ErrorMessage="Please enter Wait Period" ForeColor="Red" ControlToValidate="rtbAccrualWaitingPeriodDays"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccrualWaitingPeriodDays" runat="server" Text='<%# Eval("ACCRUAL_WAITING_PERIOD_DAYS", "{0:n0}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WAITING_DAYS_TO_AVAIL" DataType="System.Int32"
                            FilterControlWidth="70%" FilterControlAltText="Filter WAITING_DAYS_TO_AVAIL column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Waiting Days To Avail"
                            SortExpression="WAITING_DAYS_TO_AVAIL" UniqueName="WAITING_DAYS_TO_AVAIL">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbWaitingDaysToAvail" runat="server" Text='<%# Bind("WAITING_DAYS_TO_AVAIL") %>'
                                    MaxLength="4" TabIndex="306" Width="80%" NumberFormat-DecimalDigits="0"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblAccWaitAvlgReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvWaitgDaysToAvail" runat="server" Display="Dynamic"
                                    ErrorMessage="Please enter Waiting Days To Avail" ForeColor="Red" ControlToValidate="rtbWaitingDaysToAvail"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWaitingDaysToAvail" runat="server" Text='<%# Eval("WAITING_DAYS_TO_AVAIL", "{0:n0}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACCRUE_ON_THIS_MONTH" DataType="System.Int32"
                            FilterControlWidth="70%" FilterControlAltText="Filter ACCRUE_ON_THIS_MONTH column"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Accrue On This Month"
                            SortExpression="ACCRUE_ON_THIS_MONTH" UniqueName="ACCRUE_ON_THIS_MONTH">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbAccrueOnThisMonth" runat="server" Text='<%# Bind("ACCRUE_ON_THIS_MONTH") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="2" TabIndex="307" Width="80%"
                                    NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="0" Style="text-align: right">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblAccrueOnThisMonth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAccOnThisMonth" runat="server" Display="Dynamic"
                                    ErrorMessage="Please enter Accrue On This Month" ForeColor="Red" ControlToValidate="rtbAccrueOnThisMonth"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccrueOnThisMonth" runat="server" Text='<%# Eval("ACCRUE_ON_THIS_MONTH") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACCRUE_ON_THIS_DAY" DataType="System.Decimal"
                            FilterControlWidth="70%" FilterControlAltText="Filter ACCRUE_ON_THIS_DAY column"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Accrue On This Day"
                            SortExpression="ACCRUE_ON_THIS_DAY" UniqueName="ACCRUE_ON_THIS_DAY">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbAccrueOnThisDay" runat="server" Text='<%# Bind("ACCRUE_ON_THIS_DAY") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="308" Width="80%" NumberFormat-DecimalDigits="0"
                                    MaxLength="2" NumberFormat-GroupSeparator="0" Style="text-align: right">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblAccOnThisDayreq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAccrueOnThisDay" runat="server" Display="Dynamic"
                                    ErrorMessage="Please enter Accrue On This Day" ForeColor="Red" ControlToValidate="rntbAccrueOnThisDay"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccrueOnThisDay" runat="server" Text='<%# Eval("ACCRUE_ON_THIS_DAY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CARRYOVER_YTD_TYPE" FilterControlAltText="Filter CARRYOVER_YTD_TYPE column"
                            FilterControlWidth="70%" HeaderText="Carryover YTD Type" SortExpression="CARRYOVER_YTD_TYPE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="CARRYOVER_YTD_TYPE">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbSavingExclude" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CARRYOVER_YTD_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbCarryover_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                     MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="CALENDAR" Value="CALENDAR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNIVERSARY" Value="ANNIVERSARY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbCarryover" runat="server">
                                    <script type="text/javascript">
                                        function rcbCarryover_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("CARRYOVER_YTD_TYPE", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("CARRYOVER_YTD_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbCarryoverYTDType" runat="server" Text='<%# Bind("CARRYOVER_YTD_TYPE") %>'
                                    MarkFirstMatch="true"  OnClientKeyPressing="OnClientKeyPressing"
                                    EmptyMessage="Select" TabIndex="309" Width="80%">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CALENDAR" Value="CALENDAR" />
                                        <telerik:RadComboBoxItem runat="server" Text="ANNIVERSARY" Value="ANNIVERSARY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblCarryYTDTypreq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCarryoverYTDType" runat="server" Display="Dynamic"
                                    ErrorMessage="Please select Carryover YTD Type" ForeColor="Red" ControlToValidate="rcbCarryoverYTDType"
                                    ValidationGroup="vgLeaveAccrual"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCarryoverYTDType" runat="server" Text='<%# Eval("CARRYOVER_YTD_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CARRYOVER_CLI_PAY_TIME_ID" FilterControlAltText="Filter CARRYOVER_CLI_PAY_TIME_ID column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Excess CarryOver"
                            AllowFiltering="false" SortExpression="CARRYOVER_CLI_PAY_TIME_ID" UniqueName="CARRYOVER_CLI_PAY_TIME_ID">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbExcessOver" runat="server" DataTextField="leave_type"
                                    SelectedValue='<%# Bind("CARRYOVER_CLI_PAY_TIME_ID") %>' DataValueField="cli_pay_time_id"
                                    Width="80%" DataSourceID="sdsExcessCarryOver" DropDownWidth="300px" AppendDataBoundItems="true"
                                    TabIndex="310" MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith"
                                    OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select" AllowCustomText="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px; vertical-align: top">
                                                    <asp:Label ID="lblHdrLeaveType" runat="server" Text="Leave Type"></asp:Label>
                                                </td>
                                                <td style="width: 150px; vertical-align: top">
                                                    <asp:Label ID="lblHdrCliPayTimeId" runat="server" Text="Cli Pay Time Id"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px; vertical-align: top">
                                                    <asp:Label ID="lblLeaveType" runat="server" SkinID="NoBold" Text='<%# Eval("leave_type") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px; vertical-align: top">
                                                    <asp:Label ID="lblCliPayTimeId" runat="server" SkinID="NoBold" Text='<%# Eval("cli_pay_time_id") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblExcsCarryOverType" runat="server" SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PRINT_ON_CHECK_FLAG" FilterControlAltText="Filter PRINT_ON_CHECK_FLAG column"
                            HeaderText="Print On Chk?" SortExpression="PRINT_ON_CHECK_FLAG" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" UniqueName="PRINT_ON_CHECK_FLAG">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbPrintOnChk" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRINT_ON_CHECK_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbPrintOnChk_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbPrintOnChk" runat="server">
                                    <script type="text/javascript">
                                        function rcbPrintOnChk_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("PRINT_ON_CHECK_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("PRINT_ON_CHECK_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkPrintOnCheckFlag" runat="server" Checked='<%# IIF(Eval("PRINT_ON_CHECK_FLAG")="Y","True","False") %>'
                                    TabIndex="311" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkPrintOnCheckFlag" runat="server" Checked='<%# IIF(Eval("PRINT_ON_CHECK_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkPrintOnCheckFlag" runat="server" TabIndex="311" Checked="true" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PRINT_BEFORE_AVAILABLE_FLAG" FilterControlAltText="Filter PRINT_BEFORE_AVAILABLE_FLAG column"
                            HeaderText="Print Before Avail?" SortExpression="PRINT_BEFORE_AVAILABLE_FLAG"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="PRINT_BEFORE_AVAILABLE_FLAG">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbPrintBefore" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRINT_BEFORE_AVAILABLE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbPrintBefore_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbPrintBefore" runat="server">
                                    <script type="text/javascript">
                                        function rcbPrintBefore_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("PRINT_BEFORE_AVAILABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("PRINT_BEFORE_AVAILABLE_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkPrintBeforeAvailableFlag" runat="server" Checked='<%# IIF(Eval("PRINT_BEFORE_AVAILABLE_FLAG")="Y","True","False") %>'
                                    TabIndex="312" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkPrintBeforeAvailableFlag" runat="server" Checked='<%# IIF(Eval("PRINT_BEFORE_AVAILABLE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkPrintBeforeAvailableFlag" runat="server" TabIndex="312" Checked="true" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteLeaveAccrual">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsLeaveAccrual" runat="server" DefaultContainerName="PayLeaveEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_LEAVE_INFO" OrderBy="it.CLI_PAY_TIME_ID DESC">
                <InsertParameters>
                    <asp:ControlParameter ControlID="rgLeave" Name="LEAVE_ACCR_CLS_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="PRINT_BEFORE_AVAILABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="PRINT_ON_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="CLI_PAY_TIME_ID" DbType="Int32" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rgLeave" Name="LEAVE_ACCR_CLS_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:Parameter Name="PRINT_BEFORE_AVAILABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="PRINT_ON_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="CLI_PAY_TIME_ID" DbType="Int32" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsLeaveType" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                 cltv.cli_pay_time_id
                                ,cltv.leave_type
                           FROM
                                client_leave_types_view cltv
                           WHERE
                                cltv.client_pay_info_id = :P_CLI_PAY_INFO_ID AND NOT EXISTS(SELECT 1 FROM client_leave_info WHERE client_pay_info_id = :P_CLI_PAY_INFO_ID AND cli_pay_time_id = cltv.cli_pay_time_id AND leave_accr_cls_id = :LEAVE_ACCR_CLS_ID)
                           ORDER BY 
                                 cltv.leave_type ">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="P_CLI_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:ControlParameter ControlID="rgLeave" Name="LEAVE_ACCR_CLS_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsExcessCarryOver" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
                                 cltv.cli_pay_time_id
                                ,cltv.leave_type
                           FROM
                                client_leave_types_view cltv
                           WHERE
                                cltv.client_pay_info_id = :P_CLI_PAY_INFO_ID
                            ORDER BY
                                    cltv.leave_type">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="P_CLI_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfLeaveSaveChanges" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <table width="100%" style="table-layout: fixed">
                <tr>
                    <td valign="top" width="35%">
                        <telerik:RadGrid ID="rgAccrueFor" runat="server" DataSourceID="edsClientPayTimeCode"
                            AllowSorting="true" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                            AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowFilteringByColumn="false">
                            <ValidationSettings ValidationGroup="vgAccurFor" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgAccrueFor_OnGridCreated" OnCommand="rgAccrueFor_OnCommand"
                                    OnRowClick="rgPayLeave_OnRowClick" OnRowSelecting="rgPayLeave_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_LEAVE_PAY_TIME_ID"
                                AllowMultiColumnSorting="true" DataSourceID="edsClientPayTimeCode" EditMode="InPlace"
                                CommandItemDisplay="Top">
                                <CommandItemSettings AddNewRecordText="Add Accrue For" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Accrue For" CommandName="InitInsert" OnClientClick="return AccurForInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Accrue For" ForeColor="White"
                                                    CommandName="InitInsert" OnClientClick="return AccurForInsert_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTimeCodes">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        FilterControlAltText="Filter CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC column"
                                        HeaderText="Time Codes" SortExpression="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        UniqueName="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbClientPayTimeDesc" runat="server" DataTextField="client_pay_time_desc"
                                                SelectedValue='<%# Bind("CLI_PAY_TIME_ID") %>' DataValueField="cli_pay_time_id"
                                                OnClientKeyPressing="OnClientKeyPressing" HeightighlightTemplatedItems="true"
                                                DropDownWidth="200px" Filter="StartsWith" Width="65%" MarkFirstMatch="true" TabIndex="301"
                                                DataSourceID="sdsClientPayTimeCodes" EmptyMessage="Select">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblCliPayInforeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvClientPayTimeDesc" runat="server" ControlToValidate="rcbClientPayTimeDesc"
                                                ErrorMessage="Please Select Time Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAccurFor"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblClientPayTimeDesc" runat="server" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        ConfirmTextFields="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC" ConfirmTextFormatString="Are you sure you want to delete this Time Code - {0}?"
                                        UniqueName="DeleteTimeCodes">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientPayTimeCode" runat="server" DefaultContainerName="PayLeaveEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_LEAVE_PAY_TIMES" Include="CLIENT_PAY_TIME_CODES" OrderBy="it.CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgLeaveAccrual" Name="CLIENT_LEAVE_INFO_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsClientPayTimeCodes" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                        cli_pay_time_id
                                        ,client_pay_time_desc
                                        ,client_rate_factor
                               FROM
                                        client_pay_time_codes_view
                               WHERE
                                       client_pay_info_id = :P_CLIENT_PAY_INFO_ID AND cli_shift_id = 0
                                ORDER BY
                                        client_pay_time_desc">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdLeave" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                    <td valign="top" width="65%">
                        <telerik:RadGrid ID="rgAccrualTiers" runat="server" DataSourceID="edsAccrualTiers"
                            AllowSorting="true" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                            AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowFilteringByColumn="false">
                            <ValidationSettings ValidationGroup="vgAccuralTiers" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgAccrualTiers_OnGridCreated" OnCommand="rgAccrualTiers_OnCommand"
                                    OnRowClick="rgPayLeave_OnRowClick" OnRowSelecting="rgPayLeave_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace"
                                AllowMultiColumnSorting="true" DataKeyNames="LEAVE_ACCR_TIER_ID" DataSourceID="edsAccrualTiers">
                                <CommandItemSettings AddNewRecordText="Add Accrual Tier" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Accrual Tier" CommandName="InitInsert" OnClientClick="return AccrualTiersInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Accrual Tier" ForeColor="White"
                                                    CommandName="InitInsert" OnClientClick="return AccrualTiersInsert_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td style="white-space: nowrap;" align="right" width="70px">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td style="white-space: nowrap;" align="right" width="63px">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAccrualTiers">
                                        <HeaderStyle Width="50px" Wrap="false" />
                                        <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="ACCRUAL_FACTOR_PER_HOUR" FilterControlAltText="Filter ACCRUAL_FACTOR_PER_HOUR column"
                                        HeaderText="Factor" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                        DataType="System.Decimal" AutoPostBackOnFilter="true" SortExpression="ACCRUAL_FACTOR_PER_HOUR"
                                        UniqueName="ACCRUAL_FACTOR_PER_HOUR">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbAccrualFactorPerHour" runat="server" Text='<%# Bind("ACCRUAL_FACTOR_PER_HOUR") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="401" Width="80%" MaxLength="10"
                                                Type="Number" NumberFormat-DecimalDigits="5" Style="text-align: right">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblFactorReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAccrualFactor" runat="server" ControlToValidate="rtbAccrualFactorPerHour"
                                                ErrorMessage="Please enter Factor" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAccrualFactorPerHour" runat="server" Text='<%# Eval("ACCRUAL_FACTOR_PER_HOUR","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TIER_TO_MONTHS" DataType="System.Decimal"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlAltText="Filter TIER_TO_MONTHS column"
                                        FilterControlWidth="75%" HeaderText="Upto Months" SortExpression="TIER_TO_MONTHS"
                                        UniqueName="TIER_TO_MONTHS">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbTierToMonth" runat="server" Text='<%# Bind("TIER_TO_MONTHS") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="402" MaxLength="4" Width="80%"
                                                Style="text-align: right" NumberFormat-DecimalDigits="0">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblUptoMonthsReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfTierToMonth" runat="server" ControlToValidate="rtbTierToMonth"
                                                ErrorMessage="Please enter Upto Months" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTierToMonth" runat="server" Text='<%# Eval("TIER_TO_MONTHS","{0:n0}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_PERIOD_LIMIT" DataType="System.Decimal"
                                        FilterControlAltText="Filter PAY_PERIOD_LIMIT column" HeaderText="Pay Period Limit"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        SortExpression="PAY_PERIOD_LIMIT" UniqueName="PAY_PERIOD_LIMIT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbPayPeriodLimits" runat="server" Text='<%# Bind("PAY_PERIOD_LIMIT") %>'
                                                TabIndex="403" NumberFormat-DecimalDigits="5" Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="80%" MaxLength="12">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblPayPeriodLimitReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPayPeriodLimits" runat="server" ControlToValidate="rtbPayPeriodLimits"
                                                ErrorMessage="Please enter Pay Period Limit" ForeColor="Red" Display="Dynamic"
                                                ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayPeriodLimits" runat="server" Text='<%# Eval("PAY_PERIOD_LIMIT","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="YTD_LIMIT" DataType="System.Decimal" FilterControlAltText="Filter YTD_LIMIT column"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="YTD Limit"
                                        FilterControlWidth="75%" SortExpression="YTD_LIMIT" UniqueName="YTD_LIMIT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbYTDLimit" runat="server" Text='<%# Bind("YTD_LIMIT") %>'
                                                Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="404"
                                                NumberFormat-DecimalDigits="5" MaxLength="12" Width="85%">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblYTDLimitReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvYTDLimit" runat="server" ControlToValidate="rtbYTDLimit"
                                                ErrorMessage="Please enter YTD Limit" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblYTDLimit" runat="server" Text='<%# Eval("YTD_LIMIT","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MAX_BALANCE_LIMIT" DataType="System.Decimal"
                                        FilterControlAltText="Filter MAX_BALANCE_LIMIT column" HeaderText="Max Balance Limit"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        SortExpression="MAX_BALANCE_LIMIT" UniqueName="MAX_BALANCE_LIMIT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbMaxBalanceLimit" runat="server" Text='<%# Bind("MAX_BALANCE_LIMIT") %>'
                                                Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="405"
                                                NumberFormat-DecimalDigits="5" MaxLength="12" Width="85%">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMaxBalanceLimitReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvMaxBalanceLimit" runat="server" ControlToValidate="rtbMaxBalanceLimit"
                                                ErrorMessage="Please enter Max Balance Limit" ForeColor="Red" Display="Dynamic"
                                                ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMaxBalanceLimit" runat="server" Text='<%# Eval("MAX_BALANCE_LIMIT","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CARRYOVER_LIMIT" DataType="System.Decimal"
                                        FilterControlAltText="Filter CARRYOVER_LIMIT column" HeaderText="Carryover Limit"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        SortExpression="CARRYOVER_LIMIT" UniqueName="CARRYOVER_LIMIT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbCarryoverLimit" runat="server" Text='<%# Bind("CARRYOVER_LIMIT") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="406" NumberFormat-DecimalDigits="5"
                                                Style="text-align: right" MaxLength="12" Width="85%">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblCarryoverLimitReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCarryoverLimit" runat="server" ControlToValidate="rtbCarryoverLimit"
                                                ErrorMessage="Please enter Carryover Limit" ForeColor="Red" Display="Dynamic"
                                                ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCarryoverLimit" runat="server" Text='<%# Eval("CARRYOVER_LIMIT","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EXCESS_CARRYOVER_LIMIT" DataType="System.Decimal"
                                        FilterControlAltText="Filter EXCESS_CARRYOVER_LIMIT column" HeaderText="Excess Carryover Limit"
                                        FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        SortExpression="EXCESS_CARRYOVER_LIMIT" UniqueName="EXCESS_CARRYOVER_LIMIT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbExcessCarryover" runat="server" Text='<%# Bind("EXCESS_CARRYOVER_LIMIT") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="5" TabIndex="407"
                                                Style="text-align: right" MaxLength="12" Width="80%">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblExcessCarryoverReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvExcessCarryover" runat="server" ControlToValidate="rtbExcessCarryover"
                                                ErrorMessage="Please enter Excess Carryover Limit" ForeColor="Red" Display="Dynamic"
                                                ValidationGroup="vgAccuralTiers"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblExcessCarryover" runat="server" Text='<%# Eval("EXCESS_CARRYOVER_LIMIT","{0:n5}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteAccrualTiers" ConfirmTextFormatString="Are you sure you want to delete this Factor - {0}?"
                                        ConfirmTextFields="ACCRUAL_FACTOR_PER_HOUR">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsAccrualTiers" runat="server" DefaultContainerName="PayLeaveEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="LEAVE_ACCRUAL_TIERS" OrderBy="it.TIER_TO_MONTHS">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgLeaveAccrual" Name="CLIENT_LEAVE_INFO_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
