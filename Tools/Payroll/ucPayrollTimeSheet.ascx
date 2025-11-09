<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollTimeSheet.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollTimeSheet" %>
<asp:HiddenField ID="hfPayInfoIdTimeSheet" runat="server" />
<asp:HiddenField ID="hfAllowEdit" runat="server" />
<asp:HiddenField ID="hfIPEdit" runat="server" />
<asp:HiddenField ID="hfClientID" runat="server" />
<asp:HiddenField ID="hfTimeInfoID" runat="server" />
<telerik:RadScriptBlock ID="rsbTimesheet" runat="server">
    <script language="javascript" type="text/javascript">

        var RowSelect = "Y";
        var SelectedIndexes;

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfTimeInfoID.ClientID %>").value == "") {
                alert("Please add Timesheet before adding Time Code to Consider");
                return false;
            }
            if ((document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function AddIPAddress_OnClientClick(sender, args) {
            if ((document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes")) {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function rgTimeCodestoConsider_OnGridCreated(sender, args) {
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

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = browserWinHeight - 450;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (decideHt < 50)
                decideHt = 50;
            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decideHt + "px";
            }

            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgAllowedIPAddress_OnGridCreated(sender, args) {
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

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = browserWinHeight - 450;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (decideHt < 50)
                decideHt = 50;
            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decideHt + "px";
            }

            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgTimeCodestoConsider_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndexes = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgTimeCodestoConsider_OnRowSelecting(sender, args) {
            if (RowSelect == "Y") {
                if ((document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes")) {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    RowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndexes].set_selected(true);
                    RowSelect = "Y"
                }
            }
        }

        function rgTimeCodestoConsider_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valTimeCode")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgAllowedIPAddress_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndexes = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgAllowedIPAddress_OnRowSelecting(sender, args) {
            if (RowSelect == "Y") {
                if ((document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes")) {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    RowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndexes].set_selected(true);
                    RowSelect = "Y"
                }
            }
        }

        function rgAllowedIPAddress_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfIPEdit.ClientID %>").value == "Yes") || (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes")) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valAllowedIP")) {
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

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rbDelete_OnClientClicking(sender, args) {
            if (!confirm("Are you sure you want to delete the Timesheet?")) {
                args.set_cancel(true);
            }
        }

        function rntbSeq_OnKeyPress(sender, args) {
            if ((args.get_keyCode() == 45) || (args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblTimesheet" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <table width="100%" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadDataForm ID="rdfTimeSheet" runat="server" DataKeyNames="CLIENT_TIME_INFO_ID"
                            DataSourceID="edsTimesheet" ResolvedRenderMode="Classic">
                            <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="vgTimeSheet" />
                            <ItemTemplate>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblHdr" runat="server" Text="Timesheet"></asp:Label>
                                    </legend>
                                    <table id="tblTmSht" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td valign="top" style="white-space: nowrap; width: 100px">
                                                <asp:Label ID="lblBegin" runat="server" Text="Work Begin"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadComboBox ID="rcbWorkBegin" runat="server" Width="100px" MarkFirstMatch="true"
                                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# Bind("WORKWEEK_BEGINNING_DAY") %>'
                                                    TabIndex="1">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="SUNDAY" Value="1" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MONDAY" Value="2" />
                                                        <telerik:RadComboBoxItem runat="server" Text="TUESDAY" Value="3" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WEDNESDAY" Value="4" />
                                                        <telerik:RadComboBoxItem runat="server" Text="THURSDAY" Value="5" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FRIDAY" Value="6" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SATURDAY" Value="7" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvWorkBegin" Display="Dynamic" runat="server" ControlToValidate="rcbWorkBegin"
                                                    ErrorMessage="Please select Work Begin Day" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" style="width: 90px" valign="top">
                                                <asp:Label ID="lblTime" runat="server" Text="Begin Time"></asp:Label>
                                            </td>
                                            <td style="width: 130px" valign="top">
                                                <telerik:RadTimePicker ID="rdpBeginTime" BorderColor="Black" runat="server" Culture="en-US"
                                                    DbSelectedDate='<%# Bind("WORKWEEK_BEGINNING_TIME") %>' Width="100px">
                                                    <DateInput ID="diExpDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadTimePicker>
                                                <asp:Label ID="lblrfvBeginTime" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvBeginTime" Display="Dynamic" runat="server" ControlToValidate="rdpBeginTime"
                                                    ErrorMessage="Please enter Begin Time" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" valign="top">
                                                <asp:CheckBox ID="cbDailyOt" runat="server" Text="Daily OT?" TabIndex="3" Checked='<%# IIF(Eval("DAILY_OT_CALC_FLAG")="Y","True","False") %>' />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblDailyHrs" runat="server" Text="Daily Hours"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbDailyHours" MaxLength="5" NumberFormat-DecimalDigits="2"
                                                    TabIndex="4" Text='<%# Bind("DAILY_HOURS") %>' runat="server" Width="100px" NumberFormat-GroupSeparator=""
                                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvDailyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvDailyHours" runat="server" ControlToValidate="rntbDailyHours"
                                                    ErrorMessage="Please enter Daily Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:CheckBox ID="cbWeekOTFlag" runat="server" Text="Weekly OT?" TabIndex="5" Checked='<%# IIF(Eval("WEEKLY_OT_CALC_FLAG")="Y","True","False") %>' />
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:Label ID="lblWkHrs" runat="server" Text="Weekly Hours"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 110px">
                                                <telerik:RadNumericTextBox ID="rntbWeeklyHours" MaxLength="6" NumberFormat-DecimalDigits="2"
                                                    TabIndex="6" Text='<%# Bind("WEEKLY_HOURS") %>' runat="server" Width="70px" NumberFormat-GroupSeparator=""
                                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvWeeklyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvWeeklyHours" runat="server" ControlToValidate="rntbWeeklyHours"
                                                    ErrorMessage="Please enter Weekly Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 130px" valign="top">
                                                <asp:Label ID="lblRoundToMin" runat="server" Text="Rounding To Minutes"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rntbRoundingToMinutes" MaxLength="2" NumberFormat-DecimalDigits="0"
                                                    TabIndex="7" Text='<%# Bind("ROUNDING_TO_MINUTES") %>' runat="server" Width="50px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvRoundingToMinutes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvRoundingToMinutes" runat="server" ControlToValidate="rntbRoundingToMinutes"
                                                    ErrorMessage="Please enter Rounding To Minutes" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblTimeCode" runat="server" Text="OT Time Code"></asp:Label>
                                            </td>
                                            <td style="width: 240px" valign="top">
                                                <telerik:RadComboBox ID="rcbOTTimeCode" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                    Filter="StartsWith" TabIndex="8" DataValueField="CLI_PAY_TIME_ID" MarkFirstMatch="true"
                                                    AppendDataBoundItems="true" DataSourceID="sdsClientsEarnings" DropDownWidth="240px"
                                                    OnClientKeyPressing="OnClientKeyPressing" Width="160px" Height="250px" SelectedValue='<%# Bind("OT_CLI_PAY_TIME_ID") %>'
                                                    EmptyMessage="Select">
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 120px; white-space: nowrap">
                                                                    <asp:Label ID="lblPayTimeCodes" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvOTTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvOTTimeCode" runat="server" ControlToValidate="rcbOTTimeCode"
                                                    ErrorMessage="Please select OT Time Code" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:CheckBox ID="cbLunchDeduct" runat="server" Text="Auto Lunch Deduct?" TabIndex="9"
                                                    Checked='<%# IIF(Eval("AUTO_LUNCH_DEDUCT_FLAG")="Y","True","False") %>' />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="white-space: nowrap; width: 160px" valign="top">
                                                <asp:Label ID="lblMinDeduct" runat="server" Text="Lunch Minutes Deducted"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbLunchMinutesDeducted" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="10" Text='<%# Bind("DEDUCT_LUNCH_MINUTES") %>' runat="server" Width="100px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvLunchMinutesDeducted" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvLunchMinutesDeducted" runat="server" ControlToValidate="rntbLunchMinutesDeducted"
                                                    ErrorMessage="Please enter Lunch Minutes Deducted" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 165px" valign="top">
                                                <asp:Label ID="lblHrsWrkDay" runat="server" Text="Min Hours Worked Day"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbMinHoursworkedDay" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="10" Text='<%# Bind("MIN_HOURS_WORKED_DAY") %>' runat="server" Width="100px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvMinHoursworkedDay" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvMinHoursworkedDay" runat="server" ControlToValidate="rtbMinHoursworkedDay"
                                                    ErrorMessage="Please enter Min Hours Worked Day" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td align="center" width="800px">
                                                <telerik:RadButton ID="rbUpdate" runat="server" CommandName="Update" ToolTip="Update"
                                                    Text="Update" ValidationGroup="vgTimeSheet" TabIndex="11">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                    Text="Cancel" TabIndex="12">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbDelete" runat="server" CommandName="Delete" ToolTip="Delete"
                                                    Text="Delete" TabIndex="13" OnClientClicking="rbDelete_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </EditItemTemplate>
                            <EmptyDataTemplate>
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblHdr" runat="server" Text="Timesheet"></asp:Label>
                                    </legend>
                                    <table id="tblTmSht" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td rowspan="1" style="vertical-align: top; width: 4%" valign="top">
                                                <asp:ImageButton ID="imgAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Timesheet"
                                                    Width="18px" Height="18px" CommandName="InitInsert" />
                                            </td>
                                            <td valign="top" style="white-space: nowrap; width: 100px">
                                                <asp:Label ID="lblBegin" runat="server" Text="Work Begin"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadComboBox ID="rcbWorkBegin" runat="server" Width="100px" TabIndex="1">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="SUNDAY" Value="1" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MONDAY" Value="2" />
                                                        <telerik:RadComboBoxItem runat="server" Text="TUESDAY" Value="3" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WEDNESDAY" Value="4" />
                                                        <telerik:RadComboBoxItem runat="server" Text="THURSDAY" Value="5" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FRIDAY" Value="6" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SATURDAY" Value="7" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvWorkBegin" Display="Dynamic" runat="server" ControlToValidate="rcbWorkBegin"
                                                    ErrorMessage="Please select Work Begin Day" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" style="width: 90px" valign="top">
                                                <asp:Label ID="lblTime" runat="server" Text="Begin Time"></asp:Label>
                                            </td>
                                            <td style="width: 130px" valign="top">
                                                <telerik:RadTimePicker ID="rdpBeginTime" BorderColor="Black" runat="server" Culture="en-US"
                                                    Width="100px">
                                                    <DateInput ID="diExpDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadTimePicker>
                                                <asp:Label ID="lblrfvBeginTime" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvBeginTime" Display="Dynamic" runat="server" ControlToValidate="rdpBeginTime"
                                                    ErrorMessage="Please enter Begin Time" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" valign="top">
                                                <asp:CheckBox ID="cbDailyOt" runat="server" Text="Daily OT?" TabIndex="3" />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td rowspan="1" style="width: 4%">
                                            </td>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblDailyHrs" runat="server" Text="Daily Hours"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbDailyHours" MaxLength="5" NumberFormat-DecimalDigits="2"
                                                    TabIndex="4" runat="server" Width="100px" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvDailyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvDailyHours" runat="server" ControlToValidate="rntbDailyHours"
                                                    ErrorMessage="Please enter Daily Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:CheckBox ID="cbWeekOTFlag" runat="server" Text="Weekly OT?" TabIndex="5" />
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:Label ID="lblWkHrs" runat="server" Text="Weekly Hours"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 110px">
                                                <telerik:RadNumericTextBox ID="rntbWeeklyHours" MaxLength="6" NumberFormat-DecimalDigits="2"
                                                    TabIndex="6" runat="server" Width="70px" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvWeeklyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvWeeklyHours" runat="server" ControlToValidate="rntbWeeklyHours"
                                                    ErrorMessage="Please enter Weekly Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 130px" valign="top">
                                                <asp:Label ID="lblRoundToMin" runat="server" Text="Rounding To Minutes"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rntbRoundingToMinutes" MaxLength="2" NumberFormat-DecimalDigits="0"
                                                    TabIndex="7" runat="server" Width="50px" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvRoundingToMinutes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvRoundingToMinutes" runat="server" ControlToValidate="rntbRoundingToMinutes"
                                                    ErrorMessage="Please enter Rounding To Minutes" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td rowspan="1" style="width: 4%">
                                            </td>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblTimeCode" runat="server" Text="OT Time Code"></asp:Label>
                                            </td>
                                            <td style="width: 240px" valign="top">
                                                <telerik:RadComboBox ID="rcbOTTimeCode" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                    DataValueField="CLI_PAY_TIME_ID" MarkFirstMatch="true" AppendDataBoundItems="true"
                                                    TabIndex="8" DropDownWidth="240px" Width="150px" Height="250px" EmptyMessage="Select">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="Select" Value="" />
                                                    </Items>
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 120px;">
                                                                    <asp:Label ID="lblPayTimeCodes" runat="server" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvOTTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvOTTimeCode" runat="server" ControlToValidate="rcbOTTimeCode"
                                                    ErrorMessage="Please select OT Time Code" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:CheckBox ID="cbLunchDeduct" runat="server" Text="Auto Lunch Deduct?" TabIndex="9" />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td rowspan="1" style="width: 4%">
                                            </td>
                                            <td style="white-space: nowrap; width: 160px" valign="top">
                                                <asp:Label ID="lblMinDeduct" runat="server" Text="Lunch Minutes Deducted"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbLunchMinutesDeducted" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="10" runat="server" Width="100px" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvLunchMinutesDeducted" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvLunchMinutesDeducted" runat="server" ControlToValidate="rntbLunchMinutesDeducted"
                                                    ErrorMessage="Please enter Lunch Minutes Deducted" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 165px" valign="top">
                                                <asp:Label ID="lblHrsWrkDay" runat="server" Text="Min Hours Worked Day"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbMinHoursworkedDay" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="11" runat="server" Width="100px" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvMinHoursworkedDay" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvMinHoursworkedDay" runat="server" ControlToValidate="rtbMinHoursworkedDay"
                                                    ErrorMessage="Please enter Min Hours Worked Day" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </EmptyDataTemplate>
                            <InsertItemTemplate>
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblHdr" runat="server" Text="Timesheet"></asp:Label>
                                    </legend>
                                    <table id="tblTmSht" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td valign="top" style="white-space: nowrap; width: 100px">
                                                <asp:Label ID="lblBegin" runat="server" Text="Work Begin"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadComboBox ID="rcbWorkBegin" runat="server" Width="100px" SelectedValue='<%# Bind("WORKWEEK_BEGINNING_DAY") %>'
                                                    Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    TabIndex="1">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="SUNDAY" Value="1" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MONDAY" Value="2" />
                                                        <telerik:RadComboBoxItem runat="server" Text="TUESDAY" Value="3" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WEDNESDAY" Value="4" />
                                                        <telerik:RadComboBoxItem runat="server" Text="THURSDAY" Value="5" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FRIDAY" Value="6" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SATURDAY" Value="7" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblRfvDesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvWorkBegin" Display="Dynamic" runat="server" ControlToValidate="rcbWorkBegin"
                                                    ErrorMessage="Please select Work Begin Day" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" style="width: 90px" valign="top">
                                                <asp:Label ID="lblTime" runat="server" Text="Begin Time"></asp:Label>
                                            </td>
                                            <td style="width: 130px" valign="top">
                                                <telerik:RadTimePicker ID="rdpBeginTime" BorderColor="Black" runat="server" Culture="en-US"
                                                    DbSelectedDate='<%# Bind("WORKWEEK_BEGINNING_TIME") %>' Width="100px">
                                                    <DateInput ID="diExpDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadTimePicker>
                                                <asp:Label ID="lblrfvBeginTime" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvBeginTime" Display="Dynamic" runat="server" ControlToValidate="rdpBeginTime"
                                                    ErrorMessage="Please enter Begin Time" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td align="left" valign="top">
                                                <asp:CheckBox ID="cbDailyOt" runat="server" Text="Daily OT?" TabIndex="3" Checked='<%# IIF(Eval("DAILY_OT_CALC_FLAG")="Y","True","False") %>' />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblDailyHrs" runat="server" Text="Daily Hours"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbDailyHours" MaxLength="5" NumberFormat-DecimalDigits="2"
                                                    TabIndex="4" Text='<%# Bind("DAILY_HOURS") %>' runat="server" Width="100px" NumberFormat-GroupSeparator=""
                                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvDailyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvDailyHours" runat="server" ControlToValidate="rntbDailyHours"
                                                    ErrorMessage="Please enter Daily Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:CheckBox ID="cbWeekOTFlag" runat="server" Text="Weekly OT?" TabIndex="5" Checked='<%# IIF(Eval("WEEKLY_OT_CALC_FLAG")="Y","True","False") %>' />
                                            </td>
                                            <td style="width: 110px" valign="top">
                                                <asp:Label ID="lblWkHrs" runat="server" Text="Weekly Hours"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 110px">
                                                <telerik:RadNumericTextBox ID="rntbWeeklyHours" MaxLength="6" NumberFormat-DecimalDigits="2"
                                                    TabIndex="6" Text='<%# Bind("WEEKLY_HOURS") %>' runat="server" Width="70px" NumberFormat-GroupSeparator=""
                                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvWeeklyHours" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvWeeklyHours" runat="server" ControlToValidate="rntbWeeklyHours"
                                                    ErrorMessage="Please enter Weekly Hours" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 130px" valign="top">
                                                <asp:Label ID="lblRoundToMin" runat="server" Text="Rounding To Minutes"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rntbRoundingToMinutes" MaxLength="2" NumberFormat-DecimalDigits="0"
                                                    TabIndex="7" Text='<%# Bind("ROUNDING_TO_MINUTES") %>' runat="server" Width="50px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvRoundingToMinutes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvRoundingToMinutes" runat="server" ControlToValidate="rntbRoundingToMinutes"
                                                    ErrorMessage="Please enter Rounding To Minutes" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 100px" valign="top">
                                                <asp:Label ID="lblTimeCode" runat="server" Text="OT Time Code"></asp:Label>
                                            </td>
                                            <td style="width: 240px" valign="top">
                                                <telerik:RadComboBox ID="rcbOTTimeCode" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                    TabIndex="8" DataSourceID="sdsClientsEarnings" DataValueField="CLI_PAY_TIME_ID"
                                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# Bind("OT_CLI_PAY_TIME_ID") %>'
                                                    MarkFirstMatch="true" AppendDataBoundItems="true" DropDownWidth="240px" Width="150px"
                                                    Height="250px" EmptyMessage="Select">
                                                    <ItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td style="width: 120px; white-space: nowrap">
                                                                    <asp:Label ID="lblPayTimeCodes" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvOTTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvOTTimeCode" runat="server" ControlToValidate="rcbOTTimeCode"
                                                    ErrorMessage="Please select OT Time Code" Display="Dynamic" ForeColor="Red" ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:CheckBox ID="cbLunchDeduct" runat="server" Text="Auto Lunch Deduct?" Checked='<%# IIF(Eval("AUTO_LUNCH_DEDUCT_FLAG")="Y","True","False") %>'
                                                    TabIndex="9" />
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="white-space: nowrap; width: 160px" valign="top">
                                                <asp:Label ID="lblMinDeduct" runat="server" Text="Lunch Minutes Deducted"></asp:Label>
                                            </td>
                                            <td style="width: 180px" valign="top">
                                                <telerik:RadNumericTextBox ID="rntbLunchMinutesDeducted" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="10" Text='<%# Bind("DEDUCT_LUNCH_MINUTES") %>' runat="server" Width="100px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvLunchMinutesDeducted" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvLunchMinutesDeducted" runat="server" ControlToValidate="rntbLunchMinutesDeducted"
                                                    ErrorMessage="Please enter Lunch Minutes Deducted" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="white-space: nowrap; width: 165px" valign="top">
                                                <asp:Label ID="lblHrsWrkDay" runat="server" Text="Min Hours Worked Day"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadNumericTextBox ID="rtbMinHoursworkedDay" MaxLength="6" NumberFormat-DecimalDigits="3"
                                                    TabIndex="10" Text='<%# Bind("MIN_HOURS_WORKED_DAY") %>' runat="server" Width="100px"
                                                    NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvMinHoursworkedDay" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvMinHoursworkedDay" runat="server" ControlToValidate="rtbMinHoursworkedDay"
                                                    ErrorMessage="Please enter Min Hours Worked Day" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="vgTimeSheet"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td align="center" width="100%">
                                                <telerik:RadButton ID="rbSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                    Text="Save" ValidationGroup="vgTimeSheet" TabIndex="11">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                    Text="Cancel" TabIndex="12">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </InsertItemTemplate>
                        </telerik:RadDataForm>
                        <asp:EntityDataSource ID="edsTimesheet" runat="server" DefaultContainerName="PayLeaveEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_TIMESHEET_INFO">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTimeSheet" Name="CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                                <asp:Parameter Name="CLIENT_TIME_INFO_ID" DbType="Int32" />
                                <asp:Parameter Name="OT_CLI_PAY_TIME_ID" DbType="Int32" />
                                <asp:Parameter Name="WEEKLY_OT_CALC_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DAILY_OT_CALC_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="AUTO_LUNCH_DEDUCT_FLAG" DbType="String" DefaultValue="N" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTimeSheet" Name="CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                                <asp:Parameter Name="WEEKLY_OT_CALC_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DAILY_OT_CALC_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="OT_CLI_PAY_TIME_ID" DbType="Int32" />
                                <asp:Parameter Name="AUTO_LUNCH_DEDUCT_FLAG" DbType="String" DefaultValue="N" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsClientsEarnings" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT CLIENT_PAY_TIME_DESC
                                                , CLI_PAY_TIME_ID                                                                                    
                                          FROM 
                                                client_pay_time_codes_view cptcv
                                          WHERE
                                               cptcv.CLIENT_PAY_INFO_ID=:P_CLIENT_PAY_INFO_ID
                                          ORDER BY
                                               CLIENT_PAY_TIME_DESC">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTimeSheet" Name="P_CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
            <table width="100%" runat="server" style="table-layout: fixed;">
                <tr>
                    <td valign="top" width="40%">
                        <telerik:RadGrid ID="rgTimeCodestoConsider" runat="server" AllowFilteringByColumn="false"
                            AllowSorting="True" DataSourceID="edsOTCalcPayTimeCodes" GroupPanelPosition="Top"
                            ResolvedRenderMode="Classic" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="true" Width="100%">
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                <ClientEvents OnGridCreated="rgTimeCodestoConsider_OnGridCreated" OnRowClick="rgTimeCodestoConsider_OnRowClick"
                                    OnRowSelecting="rgTimeCodestoConsider_OnRowSelecting" OnCommand="rgTimeCodestoConsider_OnCommand" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valTimeCode" />
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="OT_CLI_PAY_TIME_ID"
                                DataSourceID="edsOTCalcPayTimeCodes" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                    ToolTip="Add Time Code to Consider" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkTimeConsItmTxt" runat="server" ForeColor="White" CommandName="InitInsert"
                                                    OnClientClick="return AddNewButton_OnClientClick(this);" Text="Add Time Code to Consider"
                                                    ToolTip="Add Time Code to Consider"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkTmeCodeClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkTmeCodeShowFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTimeCodes"
                                        InsertText="Save">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        FilterControlAltText="Filter CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC column"
                                        HeaderText="Time Code" SortExpression="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC"
                                        UniqueName="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbTimeCode" runat="server" DataTextField="CLIENT_PAY_TIME_DESC"
                                                SelectedValue='<%# Bind("CLI_PAY_TIME_ID") %>' DataValueField="CLI_PAY_TIME_ID"
                                                Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsTimecode"
                                                TabIndex="31" MarkFirstMatch="true" AppendDataBoundItems="true" DropDownWidth="240px"
                                                Width="160px" Height="250px" EmptyMessage="Select">
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 120px; white-space: nowrap">
                                                                <asp:Label ID="lblPayTimeCodes" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAY_TIME_DESC") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvTimeCode" runat="server" ControlToValidate="rcbTimeCode"
                                                ErrorMessage="Please select Time Code" Display="Dynamic" ForeColor="Red" ValidationGroup="valTimeCode"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayTimeCodes" runat="server" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeCodes" runat="server" Text='<%# Eval("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_TIME_OT_CALC_SEQ" DataType="System.Int32"
                                        FilterControlAltText="Filter PAY_TIME_OT_CALC_SEQ column" HeaderText="Seq" SortExpression="PAY_TIME_OT_CALC_SEQ"
                                        UniqueName="PAY_TIME_OT_CALC_SEQ" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo"
                                        FilterControlWidth="65%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbSeq" MaxLength="2" NumberFormat-DecimalDigits="0"
                                                NumberFormat-NegativePattern="" TabIndex="32" runat="server" Width="60%" NumberFormat-GroupSeparator=""
                                                Style="text-align: right;" ClientEvents-OnKeyPress="rntbSeq_OnKeyPress" Text='<%# Bind("PAY_TIME_OT_CALC_SEQ") %>'>
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeOTCalcSeq" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_TIME_OT_CALC_SEQ") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="6%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteTimeCodes" ConfirmTextFormatString="Are you sure you want to delete the Time Code - {0}?"
                                        ConfirmTextFields="CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsOTCalcPayTimeCodes" runat="server" DefaultContainerName="PayLeaveEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="OT_CALC_PAY_TIME_CODES" Include="CLIENT_PAY_TIME_CODES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfTimeInfoID" Name="CLIENT_TIME_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfTimeInfoID" Name="CLIENT_TIME_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsTimecode" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT CLIENT_PAY_TIME_DESC
                                                , CLI_PAY_TIME_ID                                                                                    
                                          FROM 
                                                client_pay_time_codes_view cptcv
                                          WHERE
                                               cptcv.CLIENT_PAY_INFO_ID=:P_CLIENT_PAY_INFO_ID
                                          ORDER BY
                                               CLIENT_PAY_TIME_DESC">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTimeSheet" Name="P_CLIENT_PAY_INFO_ID"
                                    DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                    <td valign="top" width="60%">
                        <telerik:RadGrid ID="rgAllowedIPAddress" runat="server" AllowFilteringByColumn="false"
                            DataSourceID="edsClientIPAddresses" Width="100%" AllowAutomaticDeletes="True"
                            AllowAutomaticInserts="True" AllowAutomaticUpdates="true" AllowSorting="true">
                            <ValidationSettings ValidationGroup="valAllowedIP" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                <ClientEvents OnGridCreated="rgAllowedIPAddress_OnGridCreated" OnCommand="rgAllowedIPAddress_OnCommand"
                                    OnRowClick="rgAllowedIPAddress_OnRowClick" OnRowSelecting="rgAllowedIPAddress_OnRowSelecting" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLIENT_IP_ADD_ID"
                                DataSourceID="edsClientIPAddresses" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" ToolTip="Add Allowed IP Address" OnClientClick="return AddIPAddress_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkTimeConsItmTxt" runat="server" Text="Add Allowed IP Address"
                                                    ToolTip="Add Allowed IP Address" ForeColor="White" CommandName="InitInsert" OnClientClick="return AddIPAddress_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAllowedIP"
                                        InsertText="Save">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="ALLOWED_IP_ADDRESS" FilterControlAltText="Filter ALLOWED_IP_ADDRESS column"
                                        HeaderText="IP Address" SortExpression="ALLOWED_IP_ADDRESS" UniqueName="ALLOWED_IP_ADDRESS"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAllowedIPAddresses" runat="server" Text='<%# Bind("ALLOWED_IP_ADDRESS") %>'
                                                Width="80%" MaxLength="15" Style="text-transform: uppercase" TabIndex="51" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvAllowedIPAddresses" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvAllowedIPAddresses" runat="server" ControlToValidate="rtbAllowedIPAddresses"
                                                ErrorMessage="Please enter IP Address" Display="Dynamic" ForeColor="Red" ValidationGroup="valAllowedIP"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAllowedIPAddresses" SkinID="NoBold" runat="server" Text='<%# Eval("ALLOWED_IP_ADDRESS") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="12%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="IP_ADDRESS_CHECK_METHOD" FilterControlAltText="Filter IP_ADDRESS_CHECK_METHOD column"
                                        HeaderText="Check Method" SortExpression="IP_ADDRESS_CHECK_METHOD" UniqueName="IP_ADDRESS_CHECK_METHOD"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbIPAddressCheckMethod" runat="server" SelectedValue='<%# Bind("IP_ADDRESS_CHECK_METHOD") %>'
                                                Width="90%" MaxLength="10" TabIndex="52" Filter="StartsWith" MarkFirstMatch="true"
                                                AllowCustomText="false" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="3_SEGMENTS" Value="3_SEGMENTS" />
                                                    <telerik:RadComboBoxItem runat="server" Text="4_SEGMENTS" Value="4_SEGMENTS" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvIPAddressCheckMethod" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvIPAddressCheckMethod" runat="server" ControlToValidate="rcbIPAddressCheckMethod"
                                                ErrorMessage="Please select Check Method" Display="Dynamic" ForeColor="Red" ValidationGroup="valAllowedIP"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblIPAddressCheckMethod" runat="server" SkinID="NoBold" Text='<%# Eval("IP_ADDRESS_CHECK_METHOD") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="12%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                        HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDedEffDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                MaxDate="01-01-3000" MinDate="01-01-1800">
                                                <DateInput ID="diEffDate" runat="server" TabIndex="53" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvDedEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDedEffDate" runat="server" ControlToValidate="rdpDedEffDate"
                                                ErrorMessage="Please select Eff<br/>Date" Display="Dynamic" ForeColor="Red" ValidationGroup="valAllowedIP"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                        HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDedTermDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                                MaxDate="01-01-3000" MinDate="01-01-1800">
                                                <DateInput ID="diTermDate" runat="server" TabIndex="54" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteAllowedIP" ConfirmTextFormatString="Are you sure you want to delete the IP Address - {0}?"
                                        ConfirmTextFields="ALLOWED_IP_ADDRESS">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientIPAddresses" runat="server" DefaultContainerName="PayLeaveEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_IP_ADDRESSES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfClientID" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfClientID" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
