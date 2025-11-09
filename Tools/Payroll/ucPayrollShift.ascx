<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollShift.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollShift" %>
<asp:HiddenField ID="hfPayInfoIdShift" runat="server" />
<telerik:RadScriptBlock ID="rsbPayShift" runat="server">
    <script language="javascript" type="text/javascript">

        function rgShift_OnGridCreated(sender, args) {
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
            var scrollarea = $find("<%= rgShift.ClientID%>").GridDataDiv;
            var dataHeight = $find("<%= rgShift.ClientID%>").get_masterTableView().get_element().clientHeight;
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

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdShift.ClientID %>").value == "") {
                alert("Please select Group");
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
<table id="tblShift" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadGrid ID="rgShift" runat="server" DataSourceID="edsShifts" AllowSorting="true"
                GridLines="None" Width="70%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True">
                <ValidationSettings ValidationGroup="valShift" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgShift_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_SHIFT_ID"
                    DataSourceID="edsShifts" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Shift" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Shift" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Shift" ForeColor="White"
                                        ToolTip="Add Shift" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditShift" InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_SHIFT_CODE" FilterControlAltText="Filter CLIENT_SHIFT_CODE column"
                            HeaderText="Shift Code" SortExpression="CLIENT_SHIFT_CODE" UniqueName="CLIENT_SHIFT_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbClientShiftCode" runat="server" TabIndex="1" MaxLength="10"
                                    Width="80%" Style="text-transform: uppercase" Text='<%# Bind("CLIENT_SHIFT_CODE") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvClientShiftCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvClientShiftCode" runat="server" ControlToValidate="rtbClientShiftCode"
                                    Display="Dynamic" ErrorMessage="Please enter Shift Code" ForeColor="Red" ValidationGroup="valShift"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClientShiftCode" runat="server" Text='<%# Eval("CLIENT_SHIFT_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDescription" runat="server" TabIndex="2" MaxLength="60"
                                    Style="text-transform: uppercase" Text='<%# Bind("DESCRIPTION") %>' Width="80%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valShift"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteShift" ConfirmTextFormatString="Are you sure you want to delete the Shift Code - {0}?"
                            ConfirmTextFields="CLIENT_SHIFT_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsShifts" runat="server" DefaultContainerName="PayCostingShiftEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_SHIFT_CODES" OrderBy="it.CLIENT_SHIFT_CODE">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdShift" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
