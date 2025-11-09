<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollBank.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollBank" %>
<asp:HiddenField ID="hfPayInfoIdBank" runat="server" />
<asp:HiddenField ID="hfGrpIDBank" runat="server" />
<telerik:RadScriptBlock ID="rsbPayBank" runat="server">
    <script language="javascript" type="text/javascript">

        function rgBank_OnGridCreated(sender, args) {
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

            var decideHt = browserWinHeight - 320;
            if (decideHt < 50)
                decideHt = 50;
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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

        function rcbGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblitDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblitDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblEditGLDesc")).innerHTML = lblitDescription;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdBank.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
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

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }       
      
    </script>
</telerik:RadScriptBlock>
<table id="tblBank" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgBank" runat="server" DataSourceID="edsDirectDeposits" GridLines="None"
                Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="true"
                AllowFilteringByColumn="false" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                <ValidationSettings ValidationGroup="valBank" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgBank_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="DIR_DEP_ID,CLIENT_PAY_INFO_ID"
                    DataSourceID="edsDirectDeposits" CommandItemDisplay="Top" EditMode="InPlace"
                    TableLayout="Fixed" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Bank" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Bank" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Bank" ForeColor="White"
                                        ToolTip="Add Bank" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" width="70px" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="63px" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditBank" InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="DISTRIBUTION_TYPE" FilterControlAltText="Filter DISTRIBUTION_TYPE column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Distribution Type"
                            SortExpression="DISTRIBUTION_TYPE" UniqueName="DISTRIBUTION_TYPE" FilterControlWidth="70%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDistributionType" runat="server" Width="85%" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISTRIBUTION_TYPE").CurrentFilterValue %>'
                                    AutoPostBackOnFilter="true" OnClientSelectedIndexChanged="rcbDistributionType_OnClientSelectedIndexChanged">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="No Filter" Value="NO_FILTER" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
                                        <telerik:RadComboBoxItem runat="server" Text="DIRECT" Value="DIRECT" />
                                        <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                        <telerik:RadComboBoxItem runat="server" Text="CHECKS" Value="CHECKS" />
                                        <telerik:RadComboBoxItem runat="server" Text="SRV_CHARGES" Value="SRV_CHARGES" />
                                        <telerik:RadComboBoxItem runat="server" Text="GARNISHMENT" Value="GARNISHMENT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbPayBank" runat="server">
                                    <script type="text/javascript">
                                        function rcbDistributionType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() != "NO_FILTER")
                                                tableView.filter("DISTRIBUTION_TYPE", args.get_item().get_value(), "EqualTo");
                                            else
                                                tableView.filter("DISTRIBUTION_TYPE", args.get_item().get_value(), "NoFilter");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbDistributionType" runat="server" Width="85%" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# Bind("DISTRIBUTION_TYPE") %>'
                                    TabIndex="1">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
                                        <telerik:RadComboBoxItem runat="server" Text="DIRECT" Value="DIRECT" />
                                        <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                        <telerik:RadComboBoxItem runat="server" Text="CHECKS" Value="CHECKS" />
                                        <telerik:RadComboBoxItem runat="server" Text="SRV_CHARGES" Value="SRV_CHARGES" />
                                        <telerik:RadComboBoxItem runat="server" Text="GARNISHMENT" Value="GARNISHMENT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvDistributionType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDistributionType" runat="server" ControlToValidate="rcbDistributionType"
                                    Display="Dynamic" ErrorMessage="Please select Distribution Type" ForeColor="Red"
                                    ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDistributionType" runat="server" Text='<%# Eval("DISTRIBUTION_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="BANK_NAME" FilterControlAltText="Filter BANK_NAME column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Bank Name"
                            SortExpression="BANK_NAME" UniqueName="BANK_NAME" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbBankName" runat="server" Text='<%# Bind("BANK_NAME") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="40" Style="text-transform: uppercase"
                                    TabIndex="2">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvBankName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvBankName" runat="server" ControlToValidate="rtbBankName"
                                    Display="Dynamic" ErrorMessage="Please enter Bank Name" ForeColor="Red" ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBankNme" runat="server" Text='<%# Eval("BANK_NAME") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACCOUNT_NUMBER" FilterControlAltText="Filter ACCOUNT_NUMBER column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Account Number"
                            SortExpression="ACCOUNT_NUMBER" UniqueName="ACCOUNT_NUMBER" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAccountNumber" runat="server" Text='<%# Bind("ACCOUNT_NUMBER") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="3">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvAccountNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvAccountNumber" runat="server" ControlToValidate="rtbAccountNumber"
                                    Display="Dynamic" ErrorMessage="Please enter Account Number" ForeColor="Red"
                                    ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccountNumber" runat="server" Text='<%# Eval("ACCOUNT_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ROUTING_NUMBER" FilterControlAltText="Filter ROUTING_NUMBER column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Routing Number"
                            SortExpression="ROUTING_NUMBER" UniqueName="ROUTING_NUMBER" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbRoutingNumber" runat="server" Text='<%# Bind("ROUTING_NUMBER") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="4">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvRoutingNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvRoutingNumber" runat="server" ControlToValidate="rtbRoutingNumber"
                                    Display="Dynamic" ErrorMessage="Please enter Routing Number" ForeColor="Red"
                                    ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblRoutingNumber" runat="server" Text='<%# Eval("ROUTING_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_CHK_NUM" DataType="System.Decimal" FilterControlAltText="Filter LAST_CHK_NUM column"
                            HeaderText="Last Check Number" SortExpression="LAST_CHK_NUM" UniqueName="LAST_CHK_NUM"
                            FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbLastChkNum" MaxLength="20" Text='<%# Bind("LAST_CHK_NUM") %>'
                                    TabIndex="5" Width="80%" NumberFormat-DecimalDigits="0" runat="server" NumberFormat-GroupSeparator=""
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvLastChkNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvLastChkNum" runat="server" ControlToValidate="rntbLastChkNum"
                                    Display="Dynamic" ErrorMessage="Please enter Last Check Number" ForeColor="Red"
                                    ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblLastChkNum" runat="server" Text='<%# Eval("LAST_CHK_NUM") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CHECK_NUM_FORMAT_WIDTH" DataType="System.Int16"
                            FilterControlAltText="Filter CHECK_NUM_FORMAT_WIDTH column" HeaderText="Check Num Width"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" SortExpression="CHECK_NUM_FORMAT_WIDTH"
                            UniqueName="CHECK_NUM_FORMAT_WIDTH" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbCheckNumFormateWidth" MaxLength="2" Text='<%# Bind("CHECK_NUM_FORMAT_WIDTH") %>'
                                    Width="80%" NumberFormat-DecimalDigits="0" runat="server" Style="text-align: right;"
                                    NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvCheckNumFormateWidth" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCheckNumFormateWidth" runat="server" ControlToValidate="rntbCheckNumFormateWidth"
                                    Display="Dynamic" ErrorMessage="Please enter Check Num Width" ForeColor="Red"
                                    ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCheckNumFormateWidth" runat="server" Text='<%# Eval("CHECK_NUM_FORMAT_WIDTH") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.REP_LOC_CODE" FilterControlAltText="Filter REPORTING_LOCATIONS.REP_LOC_CODE column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Department"
                            SortExpression="REPORTING_LOCATIONS.REP_LOC_CODE" UniqueName="REPORTING_LOCATIONS.REP_LOC_CODE"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbCostCenter" runat="server" DataTextField="REP_LOC_CODE"
                                    Width="90%" TabIndex="7" SelectedValue='<%# Bind("REP_LOC_ID") %>' DataValueField="REP_LOC_ID"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    Filter="StartsWith" DataSourceID="edsReportingLocation" DropDownWidth="430px"
                                    EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrLocation" runat="server" Text="Location"></asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblLocation" runat="server" SkinID="NoBold" Text='<%# Eval("REP_LOC_CODE") %>'></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepartment" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="GL Number"
                            SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbGLNumber" runat="server" DataTextField="GL_NUMBER" SelectedValue='<%# Bind("PAY_GL_ID") %>'
                                    DataValueField="pay_gl_id" DataSourceID="edsClientPayrollGl" DropDownWidth="480px"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Width="85%" TabIndex="8"
                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbGLNumber_OnClientSelectedIndexChanged"
                                    EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrGLType" runat="server" Text="GL Type"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblitGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblitGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 250px;">
                                                    <asp:Label ID="lblitDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rcbGLNumber"
                                    Display="Dynamic" ErrorMessage="Please select GL Number" ForeColor="Red" ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGLNumber" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                            HeaderText="GL Description" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditGLDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ABA_NUMBER" FilterControlAltText="Filter ABA_NUMBER column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Bank ID"
                            SortExpression="ABA_NUMBER" UniqueName="ABA_NUMBER" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbBankID" runat="server" Text='<%# Bind("ABA_NUMBER") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="9">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvBankID" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvBankID" runat="server" ControlToValidate="rtbBankID"
                                    Display="Dynamic" ErrorMessage="Please enter Bank ID" ForeColor="Red" ValidationGroup="valBank"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBankID" runat="server" Text='<%# Eval("ABA_NUMBER") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SIGNATURES.NAME" FilterControlAltText="Filter SIGNATURES.NAME column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Signature"
                            SortExpression="SIGNATURES.NAME" UniqueName="SIGNATURES.NAME" FilterControlWidth="70%">
                            <InsertItemTemplate>
                                <telerik:RadTextBox ID="rtbSignature" runat="server" Width="80%" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbSignature" runat="server" Text='<%# Eval("SIGNATURES.NAME") %>'
                                    ReadOnly="true" Width="80%" Style="text-transform: uppercase" MaxLength="30"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSignature" runat="server" Text='<%# Eval("SIGNATURES.NAME") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteBank" ConfirmTextFormatString="Are you sure you want to delete the Bank Name - {0}?"
                            ConfirmTextFields="BANK_NAME">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsReportingLocation" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableFlattening="False" EntitySetName="REPORTING_LOCATIONS" Where="it.GRP_ID=@GRP_ID"
                OrderBy="it.REP_LOC_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfGrpIDBank" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsClientPayrollGl" runat="server" DefaultContainerName="PayBankSitesEntities"
                OrderBy="it.GL_NUMBER" EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_GL"
                Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.GL_TYPE='LIABILITY'">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdBank" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsDirectDeposits" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableDelete="True" EnableFlattening="False" OrderBy="it.BANK_NAME" EnableInsert="True"
                EnableUpdate="True" EntitySetName="DIRECT_DEPOSITS" Include="CLIENT_PAYROLL_GL,REPORTING_LOCATIONS,SIGNATURES">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdBank" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="DEPOSIT_TO_TYPE" DbType="String" DefaultValue="NET" />
                    <asp:Parameter Name="ACCOUNT_TYPE" DbType="String" DefaultValue="CHECKING" />
                    <asp:Parameter Name="DISTRIBUTION_AMOUNT" DbType="String" DefaultValue="0" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
