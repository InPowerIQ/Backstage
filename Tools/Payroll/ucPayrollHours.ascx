<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollHours.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollHours" %>
<asp:HiddenField ID="hfPayInfoIdHours" runat="server" />
<asp:HiddenField ID="hfRates" runat="server" />
<telerik:RadScriptBlock ID="rsbHours" runat="server">
    <script language="javascript" type="text/javascript">
        var AllowRowSelect = "Y";
        var SelectedIndex;

        function radgrid_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function radgrid_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                    alert("Please save or cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdHours.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the Changes");
                return false;
            }
        }

        function rgRateShift_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the Changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valShiftRate")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgTimeCodes_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the Changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgTimeCodes")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }


        function rgTimeCodes_OnGridCreated(sender, args) {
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

            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = (browserWinHeight - 320) * 0.4;
            if (decideHt < 50)
                decideHt = 50;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }
            if ($find("<%= rgTimeCodes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollarea.scrollTop = $find("<%= rgTimeCodes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgRateShift_OnGridCreated(sender, args) {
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

            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = (browserWinHeight - 320) * 0.4;
            if (decideHt < 50)
                decideHt = 50;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }
            if ($find("<%= rgRateShift.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollarea.scrollTop = $find("<%= rgRateShift.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rcbPayTimeCode_OnClientSelectedIndexChanged(sender, eventArgs) {             
            if (sender.get_selectedItem() != null) {            
                var lblPayTimeDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblPayTimeDescription").innerHTML;
                var lblEdtPayTimeDesc = lblPayTimeDescription.replace("<em>", "").replace("</em>", "");

                document.getElementById(sender.get_id().replace("rcbPayTimeCode", "lblPayTimeDescription")).innerHTML = lblEdtPayTimeDesc;
                document.getElementById(sender.get_id().replace("rcbPayTimeCode", "lblPayTimeWageType")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblWageType").innerHTML;
                if ($telerik.findElement(eventArgs.get_item().get_element(), "cbOnlReqFlg").checked) {
                    document.getElementById(sender.get_id().replace("rcbPayTimeCode", "cbOnlineReqFlag")).checked = true;
                }
                else {
                     document.getElementById(sender.get_id().replace("rcbPayTimeCode", "cbOnlineReqFlag")).checked = false;
                }
                      
                $find(sender.get_id().replace("rcbPayTimeCode", "rtbeditClientPayTimeDesc")).set_value(lblEdtPayTimeDesc);
                $find(sender.get_id().replace("rcbPayTimeCode", "rtbTargetBox")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblW2TargetBox").innerHTML);
                $find(sender.get_id().replace("rcbPayTimeCode", "rntbClientRateFactor")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblPayTimeRateFactore").innerHTML);
               

                var lblEmperContribFlag = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmperContribFlag").innerHTML;
                var lblEmpeeContribFlag = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmpeeContribFlag").innerHTML;
                var lblTaxableFlag = $telerik.findElement(eventArgs.get_item().get_element(), "lblTaxableFlag").innerHTML; 
                var lblWorkedHoursFlag = $telerik.findElement(eventArgs.get_item().get_element(), "lblWorkedHoursFlag").innerHTML; 
               
                document.getElementById(sender.get_id().replace("rcbPayTimeCode", "chkEmployerContrib")).checked = (lblEmperContribFlag == "Y");
                document.getElementById(sender.get_id().replace("rcbPayTimeCode", "chkEmployeeContrib")).checked = (lblEmpeeContribFlag == "Y");
                document.getElementById(sender.get_id().replace("rcbPayTimeCode", "chkTaxableFlag")).checked = (lblTaxableFlag == "Y");
              

                if (lblWorkedHoursFlag == "N") {
                    document.getElementById(sender.get_id().replace("rcbPayTimeCode", "chkWorkedHours")).checked = false;
                }
                else {
                    document.getElementById(sender.get_id().replace("rcbPayTimeCode", "chkWorkedHours")).checked = true;
                }
            }
        }

        function rcbGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblitGLDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblGlTypes")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblitGLType").innerHTML;
            }
        }

        function rcbClientShiftCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbClientShiftCode", "lblShftCodes")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblClientShiftDescription").innerHTML;
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function AddNewBtn_OnClientClick(sender, arsg) {
            if ($find("<%= rgTimeCodes.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                alert("Please select Time Code before adding Shift Rate");
                return false;
            }
            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the Changes");
                return false;
            }
        }
        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

    
    </script>
</telerik:RadScriptBlock>
<table id="tblHours" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <table id="tblTimeCodes" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgTimeCodes" runat="server" CellSpacing="0" DataSourceID="edsClientPayTimeCodes"
                            GridLines="None" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="true" AllowSorting="true" AllowFilteringByColumn="false">
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgTimeCodes_OnGridCreated" OnCommand="rgTimeCodes_OnCommand"
                                    OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" SaveScrollPosition="true" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="vgTimeCodes" />
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_PAY_TIME_ID"
                                DataSourceID="edsClientPayTimeCodes" EditMode="InPlace" AllowMultiColumnSorting="true"
                                TableLayout="Fixed">
                                <RowIndicatorColumn Visible="False">
                                </RowIndicatorColumn>
                                <ExpandCollapseColumn Created="True">
                                </ExpandCollapseColumn>
                                <CommandItemSettings AddNewRecordText="Add Time Code" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Time Code" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Time Code" ForeColor="White"
                                                    CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTimeCodes"
                                        InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_TIME_CODES.PAY_TIME_CODE" FilterControlAltText="Filter PAY_TIME_CODES.PAY_TIME_CODE column"
                                        HeaderText="Pay Time Code" SortExpression="PAY_TIME_CODES.PAY_TIME_CODE" UniqueName="PAY_TIME_CODES.PAY_TIME_CODE"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbPayTimeCode" runat="server" DataTextField="PAY_TIME_CODE"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" HighlightTemplatedItems="true"
                                                TabIndex="1" SelectedValue='<%# Bind("PAY_TIME_CODE_ID") %>' DataValueField="PAY_TIME_CODE_ID"
                                                OnClientSelectedIndexChanged="rcbPayTimeCode_OnClientSelectedIndexChanged" Width="80%"
                                                DataSourceID="sdsPayrollTimeCodes" DropDownWidth="550px" EmptyMessage="Select"
                                                MarkFirstMatch="true" >
                                                <HeaderTemplate>
                                                    <table style="width: 550px">
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrTimeCode" runat="server" Text="Time Code"></asp:Label>
                                                            </td>
                                                             <td style="width: 150px;" align="left">
                                                                <asp:Label ID="lblHdrPayTimeDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrWageType" runat="server" Text="Wage Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;white-space: nowrap" align="right">
                                                                <asp:Label ID="lblHdrPayTimeRateFactore" runat="server" Text="Rate Factor"></asp:Label>
                                                            </td>                                                            
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblHdrEmployerContribFlag" runat="server" Text="Employer Contrib Flag"></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblHdrEmployeeContribFlag" runat="server" Text="Employee Contrib Flag"></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblHdrTaxableFlag" runat="server" Text="Taxable Flag"></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblHdrW2TargetBox" runat="server" Text="Target Box"></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblHdrPayTimeId" runat="server" Text="Pay Time Code ID "></asp:Label>
                                                            </td>
                                                             <td style="display: none;">
                                                                <asp:Label ID="lblHdrWorkedHourFlag" runat="server" Text="Worked Hour Flag"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;white-space: nowrap" align="center">
                                                                <asp:Label ID="lblHdrOnlineReqFlag" runat="server" Text="Online Request?"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                   <table style="width: 550px">
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblTimeCode" runat="server"  SkinID="NoBold" Text='<%# Eval("PAY_TIME_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 150px;" align="left">
                                                                <asp:Label ID="lblPayTimeDescription" runat="server"  SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                           <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblWageType" runat="server" SkinID="NoBold" Text='<%# Eval("wage_type") %>'></asp:Label>
                                                            </td>
                                                           <td style="width: 100px;white-space: nowrap" align="right">
                                                                <asp:Label ID="lblPayTimeRateFactore" runat="server" SkinID="NoBold"  Text='<%# Eval("RATE_FACTOR") %>'></asp:Label>
                                                            </td>                                                            
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblEmperContribFlag" runat="server" SkinID="NoBold" Text='<%# Eval("EMPOYER_CONTRIB_FLAG") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblEmpeeContribFlag" runat="server" SkinID="NoBold" Text='<%# Eval("EMPLOYEE_CONTRIB_FLAG") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblTaxableFlag" runat="server" SkinID="NoBold" Text='<%# Eval("TAXABLE_FLAG") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblW2TargetBox" runat="server" SkinID="NoBold" Text='<%# Eval("W2_TARGET_BOX") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblPayTimeId" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_TIME_CODE_ID") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblWorkedHoursFlag" runat="server" SkinID="NoBold" Text='<%# Eval("WORKED_HOURS_FLAG") %>'></asp:Label>
                                                            </td>
                                                              <td style="width: 100px;white-space: nowrap" align="center">
                                                                <asp:CheckBox ID="cbOnlReqFlg" runat="server" Enabled="false" Checked='<%# IIf(Eval("ALLOW_ONLINE_REQ_FLAG") = "Y", "true", "false") %>' />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvPayTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPayTimeCode" runat="server" ControlToValidate="rcbPayTimeCode"
                                                Display="Dynamic" ErrorMessage="Please select Pay Time Code" ForeColor="Red"
                                                ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayTimeCodes" runat="server" Text='<%# Eval("PAY_TIME_CODES.PAY_TIME_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeCode" runat="server" Text='<%# Eval("PAY_TIME_CODES.PAY_TIME_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAY_TIME_DESC" FilterControlAltText="Filter CLIENT_PAY_TIME_DESC column"
                                        HeaderText="Client Pay Time Desc" SortExpression="CLIENT_PAY_TIME_DESC" UniqueName="CLIENT_PAY_TIME_DESC"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbeditClientPayTimeDesc" runat="server" Text='<%# Bind("CLIENT_PAY_TIME_DESC") %>'
                                                Width="80%" MaxLength="60" Style="text-transform: uppercase" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvPayTimeDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPayTimeDesc" runat="server" ControlToValidate="rtbeditClientPayTimeDesc"
                                                Display="Dynamic" ErrorMessage="Please enter Client Pay Time Desc" ForeColor="Red"
                                                ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblClientPayTimeDesc" runat="server" Text='<%# Eval("CLIENT_PAY_TIME_DESC") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TIME_CLOCK_PAY_TIME_CODE" FilterControlAltText="Filter TIME_CLOCK_PAY_TIME_CODE column"
                                        HeaderText="Time Clock Hour Code" SortExpression="TIME_CLOCK_PAY_TIME_CODE" UniqueName="TIME_CLOCK_PAY_TIME_CODE"
                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbTimeClockPayTimeCode" runat="server" Width="80%" Text='<%# Bind("TIME_CLOCK_PAY_TIME_CODE") %>'
                                                MaxLength="20" Style="text-transform: uppercase" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTimeClockPayTimeCode" runat="server" Text='<%# Eval("TIME_CLOCK_PAY_TIME_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ADDITIONAL_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter ADDITIONAL_AMOUNT column" HeaderText="Additional Amount/</br>Default Rate"
                                        SortExpression="ADDITIONAL_AMOUNT" UniqueName="ADDITIONAL_AMOUNT" FilterControlWidth="75%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbAdditionalAmount" MaxLength="6" Text='<%# Bind("ADDITIONAL_AMOUNT") %>'
                                                TabIndex="4" Width="80%" NumberFormat-DecimalDigits="2" runat="server" Type="Number"
                                                NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvAdditionalAmount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAdditionalAmount" runat="server" ControlToValidate="rntbAdditionalAmount"
                                                Display="Dynamic" ErrorMessage="Please enter Additional Amount" ForeColor="Red"
                                                ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAdditionalAmount" runat="server" Text='<%#String.Format("{0:n2}", Eval("ADDITIONAL_AMOUNT")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="185px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="185px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_RATE_FACTOR" DataType="System.Decimal"
                                        FilterControlAltText="Filter CLIENT_RATE_FACTOR column" HeaderText="Factor" SortExpression="CLIENT_RATE_FACTOR"
                                        UniqueName="CLIENT_RATE_FACTOR" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbClientRateFactor" MaxLength="6" Text='<%# Bind("CLIENT_RATE_FACTOR") %>'
                                                TabIndex="5" Width="80%" NumberFormat-DecimalDigits="4" runat="server" Type="Number"
                                                NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvClientRateFactor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvClientRateFactor" runat="server" ControlToValidate="rntbClientRateFactor"
                                                Display="Dynamic" ErrorMessage="Please enter Factor" ForeColor="Red" ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblClientRateFactor" runat="server" Text='<%#String.Format("{0:n4}", Eval("CLIENT_RATE_FACTOR")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="WC_REDUCTION_FACTOR" DataType="System.Decimal"
                                        FilterControlAltText="Filter WC_REDUCTION_FACTOR column" HeaderText="WC Reduction Factor"
                                        DefaultInsertValue="0" SortExpression="WC_REDUCTION_FACTOR" UniqueName="WC_REDUCTION_FACTOR"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbWCReductionFactor" MaxLength="9" Text='<%# Bind("WC_REDUCTION_FACTOR") %>'
                                                TabIndex="6" Width="80%" NumberFormat-DecimalDigits="4" runat="server" Type="Number"
                                                NumberFormat-GroupSeparator="" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvWCReductionFactor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvWCReductionFactor" runat="server" ControlToValidate="rntbWCReductionFactor"
                                                Display="Dynamic" ErrorMessage="Please enter WC Reduction Factor" ForeColor="Red"
                                                ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblWCReductionFactor" runat="server" Text='<%#String.Format("{0:n4}", Eval("WC_REDUCTION_FACTOR")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_RATE_SCHEDULES.DESCRIPTION" FilterControlAltText="Filter CLIENT_RATE_SCHEDULES.DESCRIPTION column"
                                        HeaderText="Rate" SortExpression="CLIENT_RATE_SCHEDULES.DESCRIPTION" UniqueName="CLIENT_RATE_SCHEDULES.DESCRIPTION"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                        DataType="System.String">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbRateSeq" runat="server" DataTextField="description" SelectedValue='<%# Bind("CLI_RATE_SCH_ID") %>'
                                                DataValueField="cli_rate_sch_id" DataSourceID="sdsPayTimeCode" DropDownWidth="100px"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" HighlightTemplatedItems="true"
                                                MarkFirstMatch="true" TabIndex="7" Width="90%" EmptyMessage="Select">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvRate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRate" runat="server" ControlToValidate="rcbRateSeq"
                                                Display="Dynamic" ErrorMessage="Please select Rate" ForeColor="Red" ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRateSeq" runat="server" Text='<%# Eval("CLIENT_RATE_SCHEDULES.DESCRIPTION")%>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                                        HeaderText="W2 Target Box" SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbTargetBox" runat="server" Width="80%" Text='<%# Bind("W2_TARGET_BOX") %>'
                                                TabIndex="8" MaxLength="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTargetBox" runat="server" Text='<%# Eval("W2_TARGET_BOX") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                                        HeaderText="GL Number" SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbGLNumber" runat="server" DataTextField="GL_NUMBER" DataValueField="PAY_GL_ID"
                                                DataSourceID="edsHoursPayrollGL" DropDownWidth="550px" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="9"
                                                OnClientSelectedIndexChanged="rcbGLNumber_OnClientSelectedIndexChanged" Width="80%"
                                                SelectedValue='<%# Bind("PAY_GL_ID") %>' EmptyMessage="Select">
                                                <HeaderTemplate>
                                                    <table width="45%" style="table-layout: fixed">
                                                        <tr>
                                                            <td style="width: 15%; white-space: nowrap" align="left">
                                                                <asp:Label ID="lblHdrGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                            </td>
                                                            <td style="width: 15%; white-space: nowrap" align="left">
                                                                <asp:Label ID="lblHdrGLType" runat="server" Text="GL Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 15%; white-space: nowrap" align="left">
                                                                <asp:Label ID="lblHdrGLDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table width="45%" style="table-layout: fixed">
                                                        <tr>
                                                            <td style="width: 15%; white-space: nowrap">
                                                                <asp:Label ID="lblitGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 15%; white-space: nowrap">
                                                                <asp:Label ID="lblitGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 15%; white-space: nowrap">
                                                                <asp:Label ID="lblitGLDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rcbGLNumber"
                                                Display="Dynamic" ErrorMessage="Please select GL Number" ForeColor="Red" ValidationGroup="vgTimeCodes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEmployerGL" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_TYPE" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_TYPE column"
                                        HeaderText="GL Type" SortExpression="CLIENT_PAYROLL_GL.GL_TYPE" UniqueName="CLIENT_PAYROLL_GL.GL_TYPE"
                                        DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblGlTypes" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_TYPE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblGlTypes" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblHourGLType" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_TYPE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ACCRUE_FLAG" FilterControlAltText="Filter ACCRUE_FLAG column"
                                        HeaderText="Accrue?" SortExpression="ACCRUE_FLAG" UniqueName="ACCRUE_FLAG" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAccrueFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ACCRUE_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbAccrueFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAccure" runat="server">
                                                <script type="text/javascript">

                                                    function rcbAccrueFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ACCRUE_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ACCRUE_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkAccureFlag" runat="server" TabIndex="9" Checked='<%# IIf(Eval("ACCRUE_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkAccureFlag" runat="server" Checked='<%# IIf(Eval("ACCRUE_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkAccureFlag" runat="server" TabIndex="9" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" FilterControlAltText="Filter TAXABLE_FLAG column"
                                        HeaderText="Taxable?" SortExpression="TAXABLE_FLAG" UniqueName="TAXABLE_FLAG"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbTaxableFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbTaxableFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbTaxable" runat="server">
                                                <script type="text/javascript">

                                                    function rcbTaxableFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkTaxableFlag" runat="server" TabIndex="10" Checked='<%# IIf(Eval("TAXABLE_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkTaxableFlag" runat="server" Checked='<%# IIf(Eval("TAXABLE_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkTaxableFlag" runat="server" TabIndex="10" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                                        HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEmplyerFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbEmplyerFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbEmplyr" runat="server">
                                                <script type="text/javascript">

                                                    function rcbEmplyerFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" TabIndex="11" Checked='<%# IIf(Eval("EMPLOYER_CONTRIB_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" Checked='<%# IIf(Eval("EMPLOYER_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" TabIndex="11" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                                        HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEmplyeFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbEmplyeFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbEmplye" runat="server">
                                                <script type="text/javascript">

                                                    function rcbEmplyeFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" TabIndex="12" Checked='<%# IIf(Eval("EMPLOYEE_CONTRIB_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" Checked='<%# IIf(Eval("EMPLOYEE_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" TabIndex="12" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="SAVINGS_EXCLUDE_FLAG" FilterControlAltText="Filter SAVINGS_EXCLUDE_FLAG column"
                                        HeaderText="Savings Exclude?" SortExpression="SAVINGS_EXCLUDE_FLAG" UniqueName="SAVINGS_EXCLUDE_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbSavingsFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SAVINGS_EXCLUDE_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbSavingsFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbSaving" runat="server">
                                                <script type="text/javascript">

                                                    function rcbSavingsFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("SAVINGS_EXCLUDE_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("SAVINGS_EXCLUDE_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkSavingsExcludeFlag" runat="server" TabIndex="13" Checked='<%# IIf(Eval("SAVINGS_EXCLUDE_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkSavingsExcludeFlag" runat="server" Checked='<%# IIf(Eval("SAVINGS_EXCLUDE_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkSavingsExcludeFlag" runat="server" TabIndex="13" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DEFAULT_HOUR_FLAG" FilterControlAltText="Filter DEFAULT_HOUR_FLAG column"
                                        HeaderText="Default Hour?" SortExpression="DEFAULT_HOUR_FLAG" UniqueName="DEFAULT_HOUR_FLAG"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbHourFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DEFAULT_HOUR_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbHourFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbHour" runat="server">
                                                <script type="text/javascript">

                                                    function rcbHourFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("DEFAULT_HOUR_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("DEFAULT_HOUR_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkDefaultHourFlag" runat="server" TabIndex="14" Checked='<%# IIf(Eval("DEFAULT_HOUR_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkDefaultHourFlag" runat="server" Checked='<%# IIf(Eval("DEFAULT_HOUR_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkDefaultHourFlag" runat="server" TabIndex="14" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DEFAULT_SALARY_FLAG" FilterControlAltText="Filter DEFAULT_SALARY_FLAG column"
                                        HeaderText="Default Salary?" SortExpression="DEFAULT_SALARY_FLAG" UniqueName="DEFAULT_SALARY_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbSalFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DEFAULT_SALARY_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbSalFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbSal" runat="server">
                                                <script type="text/javascript">

                                                    function rcbSalFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("DEFAULT_SALARY_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("DEFAULT_SALARY_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkDefaultSalaryFlag" runat="server" TabIndex="15" Checked='<%# IIf(Eval("DEFAULT_SALARY_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkDefaultSalaryFlag" runat="server" Checked='<%# IIf(Eval("DEFAULT_SALARY_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkDefaultSalaryFlag" runat="server" TabIndex="15" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="INCLUDE_IN_AVG_HOURS_REPORT" FilterControlAltText="Filter INCLUDE_IN_AVG_HOURS_REPORT column"
                                        HeaderText="Include in Avg Hrs Rep?" SortExpression="INCLUDE_IN_AVG_HOURS_REPORT"
                                        UniqueName="INCLUDE_IN_AVG_HOURS_REPORT" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAvgFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("INCLUDE_IN_AVG_HOURS_REPORT").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbAvgFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAvg" runat="server">
                                                <script type="text/javascript">

                                                    function rcbAvgFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("INCLUDE_IN_AVG_HOURS_REPORT", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("INCLUDE_IN_AVG_HOURS_REPORT", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkIncludeinAvgHrsRep" runat="server" TabIndex="16" Checked='<%# IIf(Eval("INCLUDE_IN_AVG_HOURS_REPORT") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkIncludeinAvgHrsRep" runat="server" Checked='<%# IIf(Eval("INCLUDE_IN_AVG_HOURS_REPORT") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkIncludeinAvgHrsRep" runat="server" Checked="true" TabIndex="16" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="WORKED_HOURS_FLAG" FilterControlAltText="Filter WORKED_HOURS_FLAG column"
                                        HeaderText="Worked Hours?" SortExpression="WORKED_HOURS_FLAG" UniqueName="WORKED_HOURS_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbWorkedFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("WORKED_HOURS_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbWorkedFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbWorked" runat="server">
                                                <script type="text/javascript">

                                                    function rcbWorkedFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("WORKED_HOURS_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("WORKED_HOURS_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkWorkedHours" runat="server" TabIndex="17" Checked='<%# If(Eval("WORKED_HOURS_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkWorkedHours" runat="server" Checked='<%# If(Eval("WORKED_HOURS_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkWorkedHours" runat="server" Checked="true" TabIndex="17" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_TIME_CODES.DESCRIPTION" FilterControlAltText="Filter PAY_TIME_CODES.DESCRIPTION column"
                                        HeaderText="Description" SortExpression="PAY_TIME_CODES.DESCRIPTION" UniqueName="PAY_TIME_CODES.DESCRIPTION"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayTimeDescription" runat="server" Text='<%# Eval("PAY_TIME_CODES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblPayTimeDescription" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeDescriptions" runat="server" Text='<%# Eval("PAY_TIME_CODES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" />
                                    </telerik:GridTemplateColumn>                                    
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                                        HeaderText="GL Description" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLDescriptions" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAY_TIME_CODES.WAGE_TYPE" FilterControlAltText="Filter PAY_TIME_CODES.WAGE_TYPE column"
                                        HeaderText="Wage Type" SortExpression="PAY_TIME_CODES.WAGE_TYPE" UniqueName="PAY_TIME_CODES.WAGE_TYPE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayTimeWageType" runat="server" Text='<%# Eval("PAY_TIME_CODES.WAGE_TYPE") %>' 
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblPayTimeWageType" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeWageTypes" runat="server" Text='<%# Eval("PAY_TIME_CODES.WAGE_TYPE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                        HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbActiveFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbActFlg" runat="server">
                                                <script type="text/javascript">

                                                    function rcbActiveFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkActive" runat="server" TabIndex="18" Checked='<%# IIf(Eval("ACTIVE_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkActive" runat="server" Checked='<%# IIf(Eval("ACTIVE_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="18" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ALLOW_ONLINE_REQ_FLAG" FilterControlAltText="Filter ALLOW_ONLINE_REQ_FLAG column" 
                                        HeaderText="Online Request?" SortExpression="ALLOW_ONLINE_REQ_FLAG" UniqueName="ALLOW_ONLINE_REQ_FLAG" 
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbOnlineRequestFlag" runat="server" Width="70%" selectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ONLINE_REQUSET_FLAG").CurrentFilterValue %>' 
                                                 OnClientSelectedIndexChanged="rcbOnlineRequestFlag_OnClientSelectedIndexChanged" 
                                                 OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                              <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                              </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbOnlineReqFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbOnlineRequestFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")  
                                                            tableView.filter("ALLOW_ONLINE_REQ_FLAG", args.get_item().get_value(), "NoFilter");
                                                       else 
                                                            tableView.filter("ALLOW_ONLINE_REQ_FLAG", args.get_item().get_value(), "StartsWith");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>   
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbOnlineReqFlag" runat="server" TabIndex="19" Checked='<%# IIf(Eval("ALLOW_ONLINE_REQ_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbOnlineReqFlag" runat="server"  Checked='<%# IIf(Eval("ALLOW_ONLINE_REQ_FLAG") = "Y", "True", "False") %>' Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbOnlineReqFlag" runat="server"  TabIndex="19" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                   <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteTimeCodes" ConfirmTextFormatString="Are you sure you want to delete the Pay Time Code - {0}?"
                                        ConfirmTextFields="PAY_TIME_CODES.PAY_TIME_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientPayTimeCodes" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_PAY_TIME_CODES" OrderBy="it.PAY_TIME_CODES.PAY_TIME_CODE"
                            Include="PAY_TIME_CODES,CLIENT_PAYROLL_GL,CLIENT_RATE_SCHEDULES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACCRUE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="TAXABLE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="SAVINGS_EXCLUDE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DEFAULT_HOUR_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DEFAULT_SALARY_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="INCLUDE_IN_AVG_HOURS_REPORT" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="WORKED_HOURS_FLAG" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="ALLOW_ONLINE_REQ_FLAG" DbType="String"  />
                                <asp:Parameter Name="PAY_GL_ID" DbType="Int32" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="ACCRUE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="TAXABLE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="SAVINGS_EXCLUDE_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DEFAULT_HOUR_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="DEFAULT_SALARY_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="INCLUDE_IN_AVG_HOURS_REPORT" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="WORKED_HOURS_FLAG" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" DefaultValue="Y" />
                                <asp:Parameter Name="ALLOW_ONLINE_REQ_FLAG" DbType="String" />
                                <asp:Parameter Name="PAY_GL_ID" DbType="Int32" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsPayrollTimeCodes" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT ptc.pay_time_code_id
                                                              , ptc.pay_time_code
                                                              , ptc.empoyer_contrib_flag    
                                                              , ptc.employee_contrib_flag
                                                              , ptc.taxable_flag 
                                                              , ptc.w2_target_box 
                                                              , ptc.description
                                                              , ptc.rate_factor   
                                                              , ptc.worked_hours_flag
                                                              , ptc.wage_type
                                                              , ptc.allow_online_req_flag
                                                       FROM 
                                                             PAY_TIME_CODES ptc
                                                       WHERE
                                                             NOT EXISTS (SELECT 1 FROM client_pay_time_codes cptc
                                                             WHERE cptc.client_pay_info_id =:P_CLIENT_PAY_INFO_ID 
                                                             AND cptc.pay_time_code_id=ptc.pay_time_code_id)
                                                      ORDER BY
                                                            ptc.pay_time_code">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:EntityDataSource ID="edsPayTimeCodes" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="PAY_TIME_CODES" Where="(NOT EXISTS(SELECT 1 FROM client_pay_time_codes AS cptc WHERE cptc.client_pay_info_id =@CLIENT_PAY_INFO_ID AND cptc.pay_time_code_id=it.pay_time_code_id))">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClientRateSchedules" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_RATE_SCHEDULES">
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsHoursPayrollGL" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            OrderBy="it.GL_NUMBER" EntitySetName="CLIENT_PAYROLL_GL" Where="it.CLIENT_PAY_INFO_ID=@P_CLIENT_PAY_INFO_ID AND it.GL_TYPE='EXPENSE'">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsPayTimeCode" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                                     cli_rate_sch_id
                                                   , rate_seq
                                                   , description
                                            FROM 
                                                    client_rate_schedules 
                                            WHERE 
                                                   rate_seq BETWEEN 0 AND :P_NO_OF_RATES
                                            ORDER BY
                                                     rate_seq ">
                            <SelectParameters>
                                <asp:ControlParameter Name="P_NO_OF_RATES" ControlID="hfRates" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgRateShift" runat="server" DataSourceID="edsClientShiftTimeRates"
                            CellSpacing="0" GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="true" AllowSorting="true" AllowFilteringByColumn="false"
                            Width="100%">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgRateShift_OnGridCreated" OnCommand="rgRateShift_OnCommand"
                                    OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valShiftRate" />
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_SHI_RATE_ID" DataSourceID="edsClientShiftTimeRates"
                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add Shift Rates" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Shift Rate" CommandName="InitInsert" OnClientClick="return AddNewBtn_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Shift Rate" ForeColor="White"
                                                    CommandName="InitInsert" OnClientClick="return AddNewBtn_OnClientClick(this);"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditRateShift"
                                        InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE" FilterControlAltText="Filter CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE column"
                                        HeaderText="Shift Code" SortExpression="CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE"
                                        UniqueName="CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblPayTimeCode" runat="server" Text='<%# Eval("CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbClientShiftCode" runat="server" DataTextField="CLIENT_SHIFT_CODE"
                                                Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true" TabIndex="1"
                                                OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# Bind("CLI_SHIFT_ID") %>'
                                                Width="80%" DataValueField="CLI_SHIFT_ID" DataSourceID="sdsClientShiftCodes"
                                                DropDownWidth="350px" OnClientSelectedIndexChanged="rcbClientShiftCode_OnClientSelectedIndexChanged"
                                                EmptyMessage="Select">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrClientShiftCode" runat="server" Text="Shift Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrClientShiftDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblClientShiftCode" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_SHIFT_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblClientShiftDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvClientShiftCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvClientShiftCode" runat="server" ControlToValidate="rcbClientShiftCode"
                                                Display="Dynamic" ErrorMessage="Please select Shift Code" ForeColor="Red" ValidationGroup="valShiftRate"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayTimeCode" runat="server" Text='<%# Eval("CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_RATE_SCHEDULES.DESCRIPTION" FilterControlAltText="Filter CLIENT_RATE_SCHEDULES.DESCRIPTION column"
                                        HeaderText="Rate" SortExpression="CLIENT_RATE_SCHEDULES.DESCRIPTION" UniqueName="CLIENT_RATE_SCHEDULES.DESCRIPTION"
                                        DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="60%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbRateSeqe" runat="server" DataTextField="description"
                                                SelectedValue='<%# Bind("CLI_RATE_SCH_ID") %>' DataValueField="cli_rate_sch_id"
                                                OnClientKeyPressing="OnClientKeyPressing" DataSourceID="sdsTimeCodes" DropDownWidth="100px"
                                                Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true" TabIndex="2"
                                                Width="100px" EmptyMessage="Select">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvRateSeq" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvRateSeq" runat="server" ControlToValidate="rcbRateSeqe"
                                                Display="Dynamic" ErrorMessage="Please select Rate" ForeColor="Red" ValidationGroup="valShiftRate"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRateSeqe" runat="server" Text='<%# Eval("CLIENT_RATE_SCHEDULES.DESCRIPTION")%>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ADDITIONAL_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter ADDITIONAL_AMOUNT column" HeaderText="Additional Amount"
                                        SortExpression="ADDITIONAL_AMOUNT" UniqueName="ADDITIONAL_AMOUNT" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbAdditionalAmounts" MaxLength="9" Text='<%# Bind("ADDITIONAL_AMOUNT") %>'
                                                TabIndex="3" Width="80%" runat="server" Style="text-align: right;">
                                                <NegativeStyle Resize="None" />
                                                <NumberFormat DecimalDigits="2" ZeroPattern="n" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblAdditionalAmounts" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAdditionalAmounts" runat="server" ControlToValidate="rntbAdditionalAmounts"
                                                Display="Dynamic" ErrorMessage="Please enter Additional Amount" ForeColor="Red"
                                                ValidationGroup="valShiftRate"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAdditionalAmounts" runat="server" Text='<%#String.Format("{0:n2}", Eval("ADDITIONAL_AMOUNT")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="170px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_RATE_FACTOR" FilterControlAltText="Filter CLIENT_RATE_FACTOR column"
                                        HeaderText="Rate Factor" SortExpression="CLIENT_RATE_FACTOR" FilterControlWidth="80%"
                                        DataType="System.Decimal" UniqueName="CLIENT_RATE_FACTOR" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbRateFactors" MaxLength="7" Text='<%# Bind("CLIENT_RATE_FACTOR") %>'
                                                TabIndex="4" Width="80%" runat="server" Style="text-align: right;">
                                                <NegativeStyle Resize="None" />
                                                <NumberFormat DecimalDigits="4" ZeroPattern="n" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvRateFactors" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRateFactors" runat="server" ControlToValidate="rntbRateFactors"
                                                Display="Dynamic" ErrorMessage="Please enter Rate Factor" ForeColor="Red" ValidationGroup="valShiftRate"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRateFactors" runat="server" Text='<%#String.Format("{0:n4}", Eval("CLIENT_RATE_FACTOR")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_SHIFT_CODES.DESCRIPTION" FilterControlAltText="Filter CLIENT_SHIFT_CODES.DESCRIPTION column"
                                        HeaderText="Shift Description" SortExpression="CLIENT_SHIFT_CODES.DESCRIPTION"
                                        UniqueName="CLIENT_SHIFT_CODES.DESCRIPTION" DataType="System.String" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblShftCodes" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_SHIFT_CODES.DESCRIPTION") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblShftCodes" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblClientShiftDescription" runat="server" Text='<%# Eval("CLIENT_SHIFT_CODES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteRateShift" ConfirmTextFormatString="Are you sure you want to delete the Shift Code - {0}?"
                                        ConfirmTextFields="CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientShiftTimeRates" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_SHIFT_TIME_RATES" Include="CLIENT_SHIFT_CODES,CLIENT_RATE_SCHEDULES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgTimeCodes" Name="CLI_PAY_TIME_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="rgTimeCodes" Name="CLI_PAY_TIME_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClientShiftCodes" runat="server" DefaultContainerName="PayHoursEarningEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_SHIFT_CODES" Where="it.CLIENT_PAY_INFO_ID=@P_CLIENT_PAY_INFO_ID">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdHours" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsClientShiftCodes" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT  cli_shift_id
                                                   , client_shift_code
                                                   , description
                                           FROM 
                                                    client_shift_codes_view
                                           WHERE 
                                                   client_pay_info_id = :P_CLIENT_PAY_INFO_ID
                                           ORDER BY
                                                   client_shift_code">
                            <SelectParameters>
                                <asp:ControlParameter Name="P_CLIENT_PAY_INFO_ID" ControlID="hfPayInfoIdHours" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsTimeCodes" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                                     cli_rate_sch_id
                                                   , rate_seq
                                                   , description
                                           FROM 
                                                    client_rate_schedules 
                                           WHERE 
                                                   rate_seq BETWEEN 1 AND :P_NO_OF_RATES
                                           ORDER BY
                                                     rate_seq">
                            <SelectParameters>
                                <asp:ControlParameter Name="P_NO_OF_RATES" ControlID="hfRates" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfSaveChanges" runat="server" />
        </td>
    </tr>
</table>
