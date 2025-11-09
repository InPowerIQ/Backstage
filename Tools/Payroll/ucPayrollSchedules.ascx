<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollSchedules.ascx.vb"
    Inherits="Tools_ucPayrollSchedules" %>

<asp:HiddenField ID="hfPayInfoIdPayroll" runat="server" />
<asp:HiddenField ID="hfCycle" runat="server" />
<telerik:RadScriptBlock ID="rsbPay" runat="server">
    <script language="javascript" type="text/javascript">

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        var AllowRowSelect = "Y";
        var SelectedIndex;

        function rgPayroll_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgPayroll_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfSaveSchChanges.ClientID%>").value == "yes") {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgSchedule_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgSchedule_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfSaveSchChanges.ClientID%>").value == "yes") {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rcbProcessCycle_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rtbPayName = $telerik.findControl(document, "rtbPayrollName");
            if ((sender.get_selectedItem() != null) && (rtbPayName.get_value() == "")) {
                var lblCycleDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblCycleDescription").innerHTML;
                $find(sender.get_id().replace("rcbProcessCycle", "rtbPayrollName")).set_value(lblCycleDescription.replace("<em>", "").replace("</em>", ""));
            }
        }

        function rgPayroll_OnGridCreated(sender, args) {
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

            var decideHt = (browserWinHeight - 430) / 2;
            if (decideHt < 50)
                decideHt = 50;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var scrollarea = sender.GridDataDiv;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgSchedule_OnGridCreated(sender, args) {            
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

            var decideHt = (browserWinHeight - 430) / 2;
            if (decideHt < 50)
                decideHt = 50;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var scrollarea = sender.GridDataDiv;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }

        }

        window.onresize = function () {
            rgPayroll_OnGridCreated($find("<%= rgPayroll.ClientID %>"), '');
            rgSchedule_OnGridCreated($find("<%= rgSchedule.ClientID %>"), '');
        }

        function rbGenerateSchdule_OnClientClicking(sender, args) {
            if (document.getElementById("<%= hfCycle.ClientID %>").value == "Cycle") {
                alert("Please save Cycle");
                args.set_cancel(true);
            }
            else if ($find("<%= rgPayroll.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Cycle");
                args.set_cancel(true);
            }
        }

        function Payroll_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdPayroll.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfSaveSchChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function Schedule_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdPayroll.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfSaveSchChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
            else if ($find("<%= rgPayroll.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Payroll before adding Schedule.");
                return false;
            }
        }

        function rgSchedule_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveSchChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgSchedule")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgPayroll_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveSchChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valPayroll")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function PreventBackSpaceTemp(sender, e) {
            if (sender.readOnly) {
                var evt = e || window.event;
                if (evt) {
                    var keyCode = evt.charCode || evt.keyCode;
                    if (keyCode === 8) {
                        if (evt.preventDefault) {
                            evt.preventDefault();
                        } else {
                            evt.returnValue = false;
                        }
                    }
                }
            }
        }   

    </script>
</telerik:RadScriptBlock>
<table width="100%" id="tblPayrollSchedules" runat="server">
    <tr>
        <td>
            <table id="tblPayrol" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgPayroll" runat="server" DataSourceID="edsClientPayrollCycle"
                            Font-Size="Larger" Width="100%" GridLines="None" AllowAutomaticDeletes="True"
                            AllowAutomaticInserts="True" AllowSorting="true" AllowAutomaticUpdates="True">
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnGridCreated="rgPayroll_OnGridCreated" OnCommand="rgPayroll_OnCommand"
                                    OnRowClick="rgPayroll_OnRowClick" OnRowSelecting="rgPayroll_OnRowSelecting" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valPayroll" />
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLIENT_PRC_ID,CLIENT_PAY_INFO_ID,FIRST_CHECK_PERIOD_START_DATE,FIRST_CHECK_PERIOD_END_DATE,FIRST_CHECK_DATE,PERIOD_START_MTD,PERIOD_START_YTD"
                                DataSourceID="edsClientPayrollCycle" EditMode="InPlace" AllowMultiColumnSorting="true"
                                TableLayout="Fixed">
                                <CommandItemSettings AddNewRecordText="Add Payroll" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Payroll" CommandName="InitInsert" OnClientClick="return Payroll_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Payroll" ForeColor="White"
                                                    ToolTip="Add Payroll" CommandName="InitInsert" OnClientClick="return Payroll_OnClientClick(this);"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PayrollEdit"
                                        InsertText="Save">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="PAYROLL_CYCLES.PRC_CODE" FilterControlAltText="Filter PAYROLL_CYCLES.PRC_CODE column"
                                        HeaderText="Cycle" SortExpression="PAYROLL_CYCLES.PRC_CODE" UniqueName="PAYROLL_CYCLES.PRC_CODE"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayrollCycle" runat="server" Text='<%# Eval("PAYROLL_CYCLES.PRC_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbProcessCycle" runat="server" DataTextField="PRC_CODE"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" TabIndex="1" SelectedValue='<%# Bind("PRC_ID") %>'
                                                DataValueField="PRC_ID" DataSourceID="edsPayrollCycle" DropDownWidth="300px"
                                                Width="80%" HighlightTemplatedItems="true" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbProcessCycle_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 120px;" align="left">
                                                                <asp:Label ID="lblHdrCycle" runat="server" Text="Cycle"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 120px;">
                                                                <asp:Label ID="lblCycle" runat="server" SkinID="NoBold" Text='<%# Eval("PRC_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblCycleDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvProcessCycle" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvProcessCycle" runat="server" ControlToValidate="rcbProcessCycle"
                                                Display="Dynamic" ErrorMessage="Please select Cycle" ForeColor="Red" ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayrollCycle" runat="server" Text='<%# Eval("PAYROLL_CYCLES.PRC_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAYROLL_NAME" FilterControlAltText="Filter PAYROLL_NAME column"
                                        HeaderText="Payroll Name" SortExpression="PAYROLL_NAME" UniqueName="PAYROLL_NAME"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbPayrollName" runat="server" Text='<%# Bind("PAYROLL_NAME") %>'
                                                MaxLength="40" Width="80%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvPayrollName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPayrollName" runat="server" ControlToValidate="rtbPayrollName"
                                                Display="Dynamic" ErrorMessage="Please enter Payroll Name" ForeColor="Red" ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayrollName" runat="server" Text='<%# Eval("PAYROLL_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DAYS_TO_PROCESS" DataType="System.Int16" FilterControlAltText="Filter DAYS_TO_PROCESS column"
                                        HeaderText="Days To Process" SortExpression="DAYS_TO_PROCESS" UniqueName="DAYS_TO_PROCESS"
                                        FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbDayToProcss" MaxLength="2" Text='<%# Bind("DAYS_TO_PROCESS") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" Style="text-align: right;"
                                                TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvDayToProcss" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDayToProcss" runat="server" ControlToValidate="rntbDayToProcss"
                                                Display="Dynamic" ErrorMessage="Please enter Days To Process" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDayToProcss" runat="server" Text='<%# Eval("DAYS_TO_PROCESS") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_CHECK_DATE" FilterControlAltText="Filter FIRST_CHECK_DATE column"
                                        HeaderText="1st Check Date" SortExpression="FIRST_CHECK_DATE" UniqueName="FIRST_CHECK_DATE"
                                        FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpFirstCheckDate" runat="server" DbSelectedDate='<%# Bind("FIRST_CHECK_DATE")%>'
                                                Width="80%" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                <DateInput ID="diFirstCheckDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvFirstCheckDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFirstCheckDate" runat="server" ControlToValidate="rdpFirstCheckDate"
                                                Display="Dynamic" ErrorMessage="Please select 1st Check Date" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstCheckDate" runat="server" Text='<%# Eval("FIRST_CHECK_DATE","{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_CHECK_DOM" DataType="System.Int16" FilterControlAltText="Filter FIRST_CHECK_DOM column"
                                        HeaderText="1st Check DOM" SortExpression="FIRST_CHECK_DOM" UniqueName="FIRST_CHECK_DOM"
                                        FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbFirstCheckDom" MaxLength="2" Text='<%# Bind("FIRST_CHECK_DOM") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" MinValue="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="5" MaxValue="31" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstCheckDom" runat="server" Text='<%# Eval("FIRST_CHECK_DOM") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="SECOND_CHECK_DOM" DataType="System.Int16"
                                        FilterControlAltText="Filter SECOND_CHECK_DOM column" HeaderText="2nd Check DOM"
                                        SortExpression="SECOND_CHECK_DOM" UniqueName="SECOND_CHECK_DOM" FilterControlWidth="65%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbSecondCheckDom" MaxLength="2" Text='<%# Bind("SECOND_CHECK_DOM") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" MinValue="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="6" MaxValue="31" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSecondCheckDom" runat="server" Text='<%# Eval("SECOND_CHECK_DOM") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DAYS_TO_DEBIT" FilterControlAltText="Filter DAYS_TO_DEBIT column"
                                        HeaderText="Days To Debit" SortExpression="DAYS_TO_DEBIT" UniqueName="DAYS_TO_DEBIT"
                                        FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbDaysToDebit" MaxLength="2" Text='<%# Bind("DAYS_TO_DEBIT") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="7" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvDaysToDebit" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDaysToDebit" runat="server" ControlToValidate="rntbDaysToDebit"
                                                Display="Dynamic" ErrorMessage="Please enter Days To Debit" ForeColor="Red" ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDaysToDebit" runat="server" Text='<%# Eval("DAYS_TO_DEBIT") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_CHECK_PERIOD_START_DATE" FilterControlAltText="Filter FIRST_CHECK_PERIOD_START_DATE column"
                                        HeaderText="Period Start Date" SortExpression="FIRST_CHECK_PERIOD_START_DATE"
                                        UniqueName="FIRST_CHECK_PERIOD_START_DATE" FilterControlWidth="65%" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpFirstCheckPeriodStartDate" runat="server" DbSelectedDate='<%# Bind("FIRST_CHECK_PERIOD_START_DATE")%>'
                                                Width="80%" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                <DateInput ID="diFirstCheckPeriodStartDate" runat="server" DateFormat="MM-dd-yyyy"
                                                    TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvFirstCheckPeriodStartDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFirstCheckPeriodStartDate" runat="server" ControlToValidate="rdpFirstCheckPeriodStartDate"
                                                Display="Dynamic" ErrorMessage="Please select Period Start Date" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstCheckPeriodStartDate" runat="server" Text='<%# Eval("FIRST_CHECK_PERIOD_START_DATE","{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_CHECK_PERIOD_END_DATE" FilterControlAltText="Filter FIRST_CHECK_PERIOD_END_DATE column"
                                        HeaderText="Period End Date" SortExpression="FIRST_CHECK_PERIOD_END_DATE" UniqueName="FIRST_CHECK_PERIOD_END_DATE"
                                        FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpFirstCheckPeriodEndDate" runat="server" DbSelectedDate='<%# Bind("FIRST_CHECK_PERIOD_END_DATE")%>'
                                                Width="80%" MinDate="01-01-1900" MaxDate="01-01-3000">
                                                <DateInput ID="diFirstCheckPeriodEndDate" runat="server" DateFormat="MM-dd-yyyy"
                                                    TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvFirstCheckPeriodEndDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFirstCheckPeriodEndDate" runat="server" ControlToValidate="rdpFirstCheckPeriodEndDate"
                                                Display="Dynamic" ErrorMessage="Please select Period End Date" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstCheckPeriodEndDate" runat="server" Text='<%# Eval("FIRST_CHECK_PERIOD_END_DATE","{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PERIOD_START_MTD" DataType="System.Int16"
                                        FilterControlAltText="Filter PERIOD_START_MTD column" HeaderText="Period Start MTD"
                                        SortExpression="PERIOD_START_MTD" UniqueName="PERIOD_START_MTD" FilterControlWidth="65%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbPeriodStartMTD" MaxLength="1" Text='<%#  Bind("PERIOD_START_MTD") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" MinValue="1" MaxValue="5"
                                                Style="text-align: right;" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvPeriodStartMTD" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPeriodStartMTD" runat="server" ControlToValidate="rntbPeriodStartMTD"
                                                Display="Dynamic" ErrorMessage="Please enter Period Start MTD" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPeriodStartMTD" runat="server" Text='<%# Eval("PERIOD_START_MTD") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PERIOD_START_YTD" DataType="System.Int16"
                                        FilterControlAltText="Filter PERIOD_START_YTD column" HeaderText="Period Start YTD"
                                        SortExpression="PERIOD_START_YTD" UniqueName="PERIOD_START_YTD" FilterControlWidth="65%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbPeriodStartYTD" MaxLength="2" Text='<%# Bind("PERIOD_START_YTD") %>'
                                                runat="server" Width="80%" NumberFormat-DecimalDigits="0" MinValue="1" MaxValue="53"
                                                Style="text-align: right;" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvPeriodStartYTD" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPeriodStartYTD" runat="server" ControlToValidate="rntbPeriodStartYTD"
                                                Display="Dynamic" ErrorMessage="Please enter Period Start YTD" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPeriodStartYTD" runat="server" Text='<%# Eval("PERIOD_START_YTD") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_PERIODS_PER_YEAR" DataType="System.Int16"
                                        FilterControlAltText="Filter PAY_PERIODS_PER_YEAR column" HeaderText="Periods Per Year"
                                        SortExpression="PAY_PERIODS_PER_YEAR" UniqueName="PAY_PERIODS_PER_YEAR" FilterControlWidth="65%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbPayPeriodsPerYear" MaxLength="3" Text='<%# Bind("PAY_PERIODS_PER_YEAR") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" Style="text-align: right;"
                                                TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvPayPeriodsPerYear" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPayPeriodsPerYear" runat="server" ControlToValidate="rntbPayPeriodsPerYear"
                                                Display="Dynamic" ErrorMessage="Please enter Periods Per Year" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayPeriodsPerYear" runat="server" Text='<%# Eval("PAY_PERIODS_PER_YEAR") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CHECK_DATE_HOLIDAY" FilterControlAltText="Filter CHECK_DATE_HOLIDAY column"
                                        HeaderText="Check Dt Fall On Holiday" SortExpression="CHECK_DATE_HOLIDAY" UniqueName="CHECK_DATE_HOLIDAY"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateHoliday" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CHECK_DATE_HOLIDAY").CurrentFilterValue %>'
                                                Width="80%" OnClientSelectedIndexChanged="rcbCheckDateHoliday_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCheckDateHoliday" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCheckDateHoliday_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("CHECK_DATE_HOLIDAY", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("CHECK_DATE_HOLIDAY", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateHoliday" runat="server" Width="80%" EmptyMessage="Select"
                                                SelectedValue='<%# Bind("CHECK_DATE_HOLIDAY") %>' TabIndex="13" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvCheckDateHoliday" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvCheckDateHoliday" runat="server" ControlToValidate="rcbCheckDateHoliday"
                                                Display="Dynamic" ErrorMessage="Please select Check Dt Fall On Holiday" ForeColor="Red"
                                                ValidationGroup="valPayroll"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCheckDateHoliday" runat="server" Text='<%# Eval("CHECK_DATE_HOLIDAY") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CHECK_DATE_SATURDAY" FilterControlAltText="Filter CHECK_DATE_SATURDAY column"
                                        HeaderText="Check Dt Fall On Saturday" SortExpression="CHECK_DATE_SATURDAY" UniqueName="CHECK_DATE_SATURDAY"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateSaturday" runat="server" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CHECK_DATE_SATURDAY").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbCheckDateSaturday_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCheckDateSaturday" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCheckDateSaturday_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("CHECK_DATE_SATURDAY", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("CHECK_DATE_SATURDAY", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateSaturday" runat="server" Width="80%" EmptyMessage="Select"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("CHECK_DATE_SATURDAY") %>'
                                                TabIndex="14">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCheckDateSaturday" runat="server" Text='<%# Eval("CHECK_DATE_SATURDAY") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CHECK_DATE_SUNDAY" FilterControlAltText="Filter CHECK_DATE_SUNDAY column"
                                        HeaderText="Check Dt Fall On Sunday" SortExpression="CHECK_DATE_SUNDAY" UniqueName="CHECK_DATE_SUNDAY"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateSunday" runat="server" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CHECK_DATE_SUNDAY").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbCheckDateSunday_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCheckDateSunday" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCheckDateSunday_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("CHECK_DATE_SUNDAY", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("CHECK_DATE_SUNDAY", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCheckDateSunday" runat="server" Width="80%" EmptyMessage="Select"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("CHECK_DATE_SUNDAY") %>'
                                                TabIndex="15">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ADVANCE" Value="ADVANCE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="POSTPONE" Value="POSTPONE" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCheckDateSunday" runat="server" Text='<%# Eval("CHECK_DATE_SUNDAY") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                        HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="70%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbActive" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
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
                                            <asp:CheckBox ID="chkActive" runat="server" TabIndex="16" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="16" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="PayrollDelete" ConfirmTextFormatString="Are you sure you want to delete the Payroll - {0}?"
                                        ConfirmTextFields="PAYROLL_CYCLES.PRC_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsPayrollCycle" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableFlattening="False" AutoGenerateOrderByClause="false" EntitySetName="PAYROLL_CYCLES"
                            Select="it.[PRC_ID],it.[PRC_CODE],it.[DESCRIPTION]" OrderBy="it.PRC_CODE">
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClientPayrollCycle" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_PAYROLL_CYCLES" Include="PAYROLL_CYCLES" OrderBy="it.FIRST_CHECK_PERIOD_START_DATE desc, it.PAYROLL_CYCLES.PRC_CODE">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdPayroll" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdPayroll" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
            <table width="100%">
                <tr>
                    <td width="100%" align="right">
                        <telerik:RadButton ID="rbGenerateSchdule" runat="server" Text="Generate Schedule"
                            OnClientClicking="rbGenerateSchdule_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table width="100%" runat="server">
                <tr>
                    <td>
                        <table id="tblSchedule" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgSchedule" runat="server" DataSourceID="edsSchedules" AllowAutomaticDeletes="True"
                                        AllowAutomaticInserts="True" AllowSorting="true" AllowAutomaticUpdates="True"
                                        GridLines="None" Width="100%">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnGridCreated="rgSchedule_OnGridCreated" OnCommand="rgSchedule_OnCommand"
                                                OnRowClick="rgSchedule_OnRowClick" OnRowSelecting="rgSchedule_OnRowSelecting" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                                        </ClientSettings>
                                        <ValidationSettings ValidationGroup="vgSchedule" />
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_PRC_ID,PAYROLL_SCH_ID"
                                            TableLayout="Fixed" EditMode="InPlace" DataSourceID="edsSchedules" CommandItemDisplay="Top"
                                            AllowMultiColumnSorting="true">
                                            <CommandItemSettings AddNewRecordText="Add Schedule" />
                                            <CommandItemTemplate>
                                                <table id="tblCommandtemplate" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add Schedule" CommandName="InitInsert" OnClientClick="return Schedule_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Schedule" ForeColor="White"
                                                                ToolTip="Add Schedule" CommandName="InitInsert" OnClientClick="return Schedule_OnClientClick(this);"></asp:LinkButton>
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
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSchedule">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="PAYROLL_STATUS" FilterControlAltText="Filter PAYROLL_STATUS column"
                                                    HeaderText="Payroll Status" SortExpression="PAYROLL_STATUS" UniqueName="PAYROLL_STATUS"
                                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                    <InsertItemTemplate>
                                                        <telerik:RadTextBox ID="rtbPayrollStatus" runat="server" Text='<%# Bind("PAYROLL_STATUS") %>'
                                                            ReadOnly="true" MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvPayrollStatus" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvPayrollStatus" runat="server" ErrorMessage="Please enter Payroll Status"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rtbPayrollStatus" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblPayrollStatus" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_STATUS") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayrollStatus" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_STATUS") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAYROLL_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAYROLL_DATE column"
                                                    HeaderText="Process Date" SortExpression="PAYROLL_DATE" UniqueName="PAYROLL_DATE"
                                                    FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpPayDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("PAYROLL_DATE") %>'>
                                                            <DateInput ID="diPayDate" runat="server" DateFormat="ddd MM-dd-yyyy" TabIndex="1"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvPayDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvPayDate" runat="server" ErrorMessage="Please select Process Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpPayDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayrollDate" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_DATE","{0:ddd MM-dd-yyyy}").ToString.ToUpper %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAYROLL_CHECK_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter PAYROLL_CHECK_DATE column" HeaderText="Check Date"
                                                    SortExpression="PAYROLL_CHECK_DATE" UniqueName="PAYROLL_CHECK_DATE" FilterControlWidth="65%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpCheckDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("PAYROLL_CHECK_DATE") %>'>
                                                            <DateInput ID="diCheckDate" runat="server" DateFormat="ddd MM-dd-yyyy" TabIndex="2"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvCheckDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvCheckDate" runat="server" ErrorMessage="Please select Check Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpCheckDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayrollCheckDate" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_CHECK_DATE","{0:ddd MM-dd-yyyy}").ToString.ToUpper %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CLIENT_DEBIT_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter CLIENT_DEBIT_DATE column" HeaderText="Debit Date"
                                                    SortExpression="CLIENT_DEBIT_DATE" UniqueName="CLIENT_DEBIT_DATE" FilterControlWidth="65%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpClientDebitDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("CLIENT_DEBIT_DATE") %>'>
                                                            <DateInput ID="diClientDebitDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvClientDebitDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvClientDebitDate" runat="server" ErrorMessage="Please select Debit Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpClientDebitDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblClientDebitate" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEBIT_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAY_PERIOD_START_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter PAY_PERIOD_START_DATE column" HeaderText="Period Start Date"
                                                    SortExpression="PAY_PERIOD_START_DATE" UniqueName="PAY_PERIOD_START_DATE" FilterControlWidth="65%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpPayPeriodStartDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("PAY_PERIOD_START_DATE") %>'>
                                                            <DateInput ID="diPayPeriodStartDate" runat="server" DateFormat="ddd MM-dd-yyyy" TabIndex="4"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvPayPeriodStartDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvPayPeriodStartDate" runat="server" ErrorMessage="Please select Period Start Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpPayPeriodStartDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayPeriodStartDate" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_PERIOD_START_DATE","{0:ddd MM-dd-yyyy}").ToString.ToUpper %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAY_PERIOD_END_DATE" FilterControlAltText="Filter PAY_PERIOD_END_DATE column"
                                                    HeaderText="Period End Date" SortExpression="PAY_PERIOD_END_DATE" UniqueName="PAY_PERIOD_END_DATE"
                                                    FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpPayPeriodEndDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("PAY_PERIOD_END_DATE") %>'>
                                                            <DateInput ID="diPayPeriodEndDate" runat="server" DateFormat="ddd MM-dd-yyyy" TabIndex="5"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvPayPeriodEndDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvPayPeriodEndDate" runat="server" ErrorMessage="Please select Period End Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpPayPeriodEndDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayPeriodEndDate" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_PERIOD_END_DATE","{0:ddd MM-dd-yyyy}").ToString.ToUpper %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAY_PERIOD_NUMBER" DataType="System.Int16"
                                                    FilterControlAltText="Filter PAY_PERIOD_NUMBER column" HeaderText="Period YTD"
                                                    SortExpression="PAY_PERIOD_NUMBER" UniqueName="PAY_PERIOD_NUMBER" FilterControlWidth="65%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbPayPeriodNumber" runat="server" Text='<%# Bind("PAY_PERIOD_NUMBER") %>'
                                                            TabIndex="6" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" Width="80%"
                                                            Style="text-align: right;" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvPayPeriodNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvPayPeriodNumber" runat="server" ErrorMessage="Please enter Period YTD"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rntbPayPeriodNumber" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayPeriodNumber" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_PERIOD_NUMBER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAY_PERIOD_NUMBER_MTD" DataType="System.Int16"
                                                    FilterControlAltText="Filter PAY_PERIOD_NUMBER_MTD column" HeaderText="Period MTD"
                                                    SortExpression="PAY_PERIOD_NUMBER_MTD" UniqueName="PAY_PERIOD_NUMBER_MTD" FilterControlWidth="65%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbperiodMtd" runat="server" Text='<%# Bind("PAY_PERIOD_NUMBER_MTD") %>'
                                                            TabIndex="7" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" Width="80%"
                                                            Style="text-align: right;" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvperiodMtd" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvperiodMtd" runat="server" ErrorMessage="Please enter Period MTD"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rntbperiodMtd" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayPeriodNumberMTD" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_PERIOD_NUMBER_MTD") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="SYSTEM_CHECK_DATE" FilterControlAltText="Filter SYSTEM_CHECK_DATE column"
                                                    HeaderText="System Check Date" SortExpression="SYSTEM_CHECK_DATE" UniqueName="SYSTEM_CHECK_DATE"
                                                    FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <EditItemTemplate>
                                                        <telerik:RadDatePicker ID="rdpSysChkDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("SYSTEM_CHECK_DATE") %>'>
                                                            <DateInput ID="diSysChkDate" runat="server" DateFormat="ddd MM-dd-yyyy" TabIndex="8"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvSysChkDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvSysChkDate" runat="server" ErrorMessage="Please select System Check Date"
                                                            ValidationGroup="vgSchedule" ControlToValidate="rdpSysChkDate" Display="Dynamic"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSystemCheckDate" runat="server" SkinID="NoBold" Text='<%# Eval("SYSTEM_CHECK_DATE","{0:ddd MM-dd-yyyy}").ToString.ToUpper  %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                    UniqueName="DeleteSchedule" ConfirmTextFormatString="Are you sure you want to delete the Schedule - {0}?"
                                                    ConfirmTextFields="PAYROLL_STATUS">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsSchedules" runat="server" DefaultContainerName="PayLegalGLEntities"
                                        EnableDelete="True" EnableFlattening="False" OrderBy="it.PAYROLL_DATE,it.PAY_PERIOD_NUMBER"
                                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAYROLL_SCHEDULES">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="rgPayroll" Name="CLIENT_PRC_ID" DbType="Int32" PropertyName="SelectedValue" />
                                            <asp:Parameter Name="PAYROLL_STATUS" DbType="String" DefaultValue="OPEN" />
                                        </InsertParameters>
                                    </asp:EntityDataSource>
                                    <asp:HiddenField ID="hfSaveSchChanges" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
