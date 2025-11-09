<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollBilling.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollBilling" %>
<asp:HiddenField ID="hfPayInfoIdBilling" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">
        function rcbPaySrvCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rgBilling_OnGridCreated(sender, args) {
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
            var scrollArea = sender.GridDataDiv;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollArea != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgBilling.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgBilling.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    $find("<%= rgBilling.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgBilling.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("<%= rgBilling.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgBilling.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                }
            }

        }


        function rcbPaySrvCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem != null) {
                document.getElementById(sender.get_id().replace("rcbPaySrvCode", "lblPayServicesDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblPayDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbPaySrvCode", "lblInsFeeScheduleType")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblPayFeeType").innerHTML;
                $find(sender.get_id().replace("rcbPaySrvCode", "rtbPayrollDisplayOrder")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblPayOrder").innerHTML);
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function AddNewButton_OnClientClick(sender) {
            if (document.getElementById("<%= hfPayInfoIdBilling.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
        }              
    </script>
</telerik:RadScriptBlock>
<table width="90%" id="tblBilling" runat="server">
    <tr>
        <td>
            <telerik:RadGrid ID="rgBilling" runat="server" DataSourceID="edsClientPayrollServices"
                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                Width="100%" AllowFilteringByColumn="false">
                <ValidationSettings ValidationGroup="valBilling" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgBilling_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_PAY_SRV_ID,CLIENT_PAY_INFO_ID"
                    DataSourceID="edsClientPayrollServices" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Billing" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td width="1%">
                                    <asp:ImageButton ID="AddNewRecordButton" ToolTip="Add Billing" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Billing" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" width="92%" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditReport" InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.PAY_SRV_CODE" FilterControlAltText="Filter PAYROLL_SERVICES.PAY_SRV_CODE  column"
                            HeaderText="Pay Srv Code" SortExpression="PAYROLL_SERVICES.PAY_SRV_CODE" UniqueName="PAYROLL_SERVICES.PAY_SRV_CODE"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditEarnings" runat="server" Text='<%# Eval("PAYROLL_SERVICES.PAY_SRV_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbPaySrvCode" runat="server" DataTextField="PAY_SRV_CODE"
                                    Width="80%" SelectedValue='<%# Bind("PAY_SRV_ID") %>' DataValueField="PAY_SRV_ID"
                                    HighlightTemplatedItems="true" DataSourceID="edsPayrollServices" DropDownWidth="700px"
                                    EmptyMessage="Select" OnClientKeyPressing="rcbPaySrvCode_OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    Height="200px" OnClientSelectedIndexChanged="rcbPaySrvCode_OnClientSelectedIndexChanged"
                                    TabIndex="1">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrPayService" runat="server" Text="Services"></asp:Label>
                                                </td>
                                                <td style="width: 300px;" align="left">
                                                    <asp:Label ID="lblHdrPayDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrPayFeeType" runat="server" Text="Fee Type"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrPayOrder" runat="server" Text="Order"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblPayService" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_SRV_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblPayDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblPayFeeType" runat="server" SkinID="NoBold" Text='<%# Eval("FEE_SCHEDULE_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblPayOrder" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_ORDER") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvPaySrvCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvPaySrvCode" runat="server" ControlToValidate="rcbPaySrvCode"
                                    ErrorMessage="Please select Pay Srv Code" Display="Dynamic" ForeColor="Red" ValidationGroup="valBilling"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarnings" runat="server" Text='<%# Eval("PAYROLL_SERVICES.PAY_SRV_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.DESCRIPTION" FilterControlAltText="Filter PAYROLL_SERVICES.DESCRIPTION column"
                            HeaderText="Description" SortExpression="PAYROLL_SERVICES.DESCRIPTION" UniqueName="PAYROLL_SERVICES.DESCRIPTION"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPayServicesDescription" runat="server" Text='<%# Eval("PAYROLL_SERVICES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPayServicesDescription" runat="server" Text='<%# Eval("PAYROLL_SERVICES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblPayServicesDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE" FilterControlAltText="Filter PAYROLL_SERVICES.FEE_SCHEDULE_TYPE column"
                            HeaderText="Fee Schedule Type" SortExpression="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE"
                            UniqueName="PAYROLL_SERVICES.FEE_SCHEDULE_TYPE" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditFeeScheduleType" runat="server" Text='<%# Eval("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblFeeScheduleType" runat="server" Text='<%# Eval("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsFeeScheduleType" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_ORDER column"
                            HeaderText="Display Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbPayrollDisplayOrder" MaxLength="3" Text='<%# Bind("DISPLAY_ORDER") %>'
                                    runat="server" TabIndex="1" NumberFormat-DecimalDigits="0" NumberFormat-AllowRounding="false"
                                    NumberFormat-GroupSeparator="" Width="60%" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvPayrollDisplayOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvPayrollDisplayOrder" runat="server" ControlToValidate="rtbPayrollDisplayOrder"
                                    ErrorMessage="Please enter Display Order" Display="Dynamic" ForeColor="Red" ValidationGroup="valBilling"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbPayrollDisplayOrder" MaxLength="3" NumberFormat-AllowRounding="false"
                                    Text='<%# Bind("DISPLAY_ORDER") %>' runat="server" TabIndex="2" NumberFormat-DecimalDigits="0"
                                    NumberFormat-GroupSeparator="" Width="60%" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvIPayrollDisplayOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvPayrollDisplayOrder" runat="server" ControlToValidate="rtbPayrollDisplayOrder"
                                    ErrorMessage="Please enter Display Order" Display="Dynamic" ForeColor="Red" ValidationGroup="valBilling"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPayrollDisplayOrder" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Pay Srv Code - {0}?"
                            ConfirmTextFields="PAYROLL_SERVICES.PAY_SRV_CODE" FilterControlAltText="Filter column column"
                            UniqueName="DeleteReport">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientPayrollServices" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_PAYROLL_SERVICES" Include="PAYROLL_SERVICES" OrderBy="it.DISPLAY_ORDER">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdBilling" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsPayrollServices" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                EnableFlattening="False" EntitySetName="PAYROLL_SERVICES" OrderBy="it.DISPLAY_ORDER"
                Where="(NOT EXISTS (SELECT 1 FROM client_payroll_services As cps WHERE cps.client_pay_info_id = @CLIENT_PAY_INFO_ID AND cps.pay_srv_id = it.pay_srv_id))">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdBilling" Name="CLIENT_PAY_INFO_ID" PropertyName="Value"
                        DbType="Int16" />
                </WhereParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
