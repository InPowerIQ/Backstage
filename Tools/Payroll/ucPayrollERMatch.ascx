<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollERMatch.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollERMatch" %>
<asp:HiddenField ID="hfPayInfoIdERMatch" runat="server" />
<telerik:RadScriptBlock ID="rsbPayERMatch" runat="server">
    <script language="javascript" type="text/javascript">
        var AllowRowSelect = "Y";
        var SelectedIndex;
              
        function RuleInsert_OnClientClick(sender) {
            if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                alert("Please Save or Cancel the changes.");
                return false;
            }
            else if ($find("<%= rgERMatch.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select ER Match before adding Rule.");
                return false;
            }
        }

        function YTDLimitsInsert_OnClientClick(sender) {
            if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                alert("Please Save or Cancel the changes.");
                return false;
            }
            else if ($find("<%= rgERMatch.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select ER Match before adding YTD Limit.");
                return false;
            }
        }


        function rgERMatch_OnGridCreated(sender, args) {
                       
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
            // To get the Remaining Space in Browser Window
            browserWinHeight = (browserWinHeight - 280);

            var scrollArea = $find("<%= rgERMatch.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.5;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgERMatch.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgERMatch.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgERMatch.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgERMatch.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgERMatch.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("<%= rgERMatch.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgERMatch.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgRules_OnGridCreated(sender, args) {
            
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
            var scrollArea = $find("<%= rgRules.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.4;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgRules.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgRules.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgRules.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgRules.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgRules.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgRules.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgRules.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgYTDLimits_OnGridCreated(sender, args) {
            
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
            var scrollArea = $find("<%= rgYTDLimits.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.4;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgYTDLimits.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgYTDLimits.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgYTDLimits.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgYTDLimits.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgYTDLimits.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("<%= rgYTDLimits.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgYTDLimits.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rcbGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblEditERGLDesc")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblWorkGLNumDescription").innerHTML;
            }
        }

        function rcbGLNumber_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblEditERGLDesc")).innerHTML = "";
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                args.set_cancel(true);
            }
        }
        
        function rgERMatch_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valERMatch")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function ERMatchInsert_OnClientClick(sender) {
            if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                alert("Please Save or Cancel the changes");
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

        function rgRules_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valRules")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgYTDLimits_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valYTDLimits")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }
        
        function rgERMatch_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if ((document.getElementById("<%= hfSaveERChanges.ClientID %>").value == "yes")) {
                    alert("Please Save or Cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgERMatch_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblERMatchs" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgERMatch" runat="server" DataSourceID="edsClientMatchHdrs"
                AllowFilteringByColumn="false" AllowSorting="true" ResolvedRenderMode="Classic"
                GroupPanelPosition="Top" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True">
                <ValidationSettings ValidationGroup="valERMatch" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgERMatch_OnGridCreated" OnCommand="rgERMatch_OnCommand"
                        OnRowSelecting="rgERMatch_OnRowSelecting" OnRowClick="rgERMatch_OnRowClick" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_MCH_HDR_ID" DataSourceID="edsClientMatchHdrs" TableLayout="Fixed"
                    EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true" AllowAutomaticDeletes="True"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add ER Match" CommandName="InitInsert" OnClientClick="return ERMatchInsert_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add ER Match" ForeColor="White"
                                        ToolTip="Add ER Match" CommandName="InitInsert" OnClientClick="return ERMatchInsert_OnClientClick(this);"></asp:LinkButton>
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditERMatch"
                            InsertText="Save" UpdateText="Update">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="MATCH_CODE" FilterControlAltText="Filter MATCH_CODE column"
                            DataType="System.String" HeaderText="ER Match Code" SortExpression="MATCH_CODE"
                            UniqueName="MATCH_CODE" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMatchCode" runat="server" Text='<%# Bind("MATCH_CODE") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="80%" MaxLength="10"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvMatchCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvMatchCode" runat="server" ControlToValidate="rtbMatchCode"
                                    Display="Dynamic" ErrorMessage="Please enter ER Match Code" ForeColor="Red" ValidationGroup="valERMatch"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMatchCode" runat="server" Text='<%# Eval("MATCH_CODE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="95%" MaxLength="60"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valERMatch"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DRAFT_FLAG" FilterControlAltText="Filter DRAFT_FLAG column"
                            HeaderText="Draft?" SortExpression="DRAFT_FLAG" UniqueName="DRAFT_FLAG" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDraftFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbDraftFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbDraftFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbDraftFlag_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DRAFT_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DRAFT_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    TabIndex="3" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    TabIndex="3" Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkDraftFlag" runat="server" Checked="true" TabIndex="3" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MATCH_TYPE" FilterControlAltText="Filter MATCH_TYPE column"
                            DataType="System.String" HeaderText="Type" SortExpression="MATCH_TYPE" UniqueName="MATCH_TYPE"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbMatchType" runat="server" Width="85%" DropDownWidth="100px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    TabIndex="4" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("MATCH_TYPE").CurrentFilterValue %>'
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="TitleIndexChanged">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                        <telerik:RadComboBoxItem runat="server" Text="DEDUCTION" Value="DEDUCTION" />
                                        <telerik:RadComboBoxItem runat="server" Text="NON_ELECT" Value="NON_ELECT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbMatchType" runat="server">
                                    <script type="text/javascript">
                                        function TitleIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() != "All")
                                                tableView.filter("MATCH_TYPE", args.get_item().get_value(), "EqualTo");
                                            else
                                                tableView.filter("MATCH_TYPE", args.get_item().get_value(), "NoFilter");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbMatchType" runat="server" SelectedValue='<%# Bind("MATCH_TYPE") %>'
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                    HighlightTemplatedItems="true" Width="80%" TabIndex="4">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="DEDUCTION" Value="DEDUCTION" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="NON_ELECT" Value="NON_ELECT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbMatchType"
                                    ErrorMessage="Please select Type" Display="Dynamic" ForeColor="Red" ValidationGroup="valERMatch"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditMatchType" runat="server" Text='<%# Eval("MATCH_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMatchType" runat="server" Text='<%# Eval("MATCH_TYPE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                            HeaderText="GL Num" SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbGLNumber" runat="server" DataTextField="GL_NUMBER" SelectedValue='<%# Bind("PAY_GL_ID") %>'
                                    DataValueField="PAY_GL_ID" DataSourceID="edsWorkClientPayrollGL" DropDownWidth="500px"
                                    OnClientDropDownClosed="rcbGLNumber_OnClientDropDownClosed" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" Filter="StartsWith" TabIndex="5" ChangeTextOnKeyBoardNavigation="true"
                                    AllowCustomText="true" OnClientKeyPressing="OnClientKeyPressing" Height="200px"
                                    Width="80%" OnClientSelectedIndexChanged="rcbGLNumber_OnClientSelectedIndexChanged"
                                    EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLType" runat="server" Text="GL Type"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLNumDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblWorkGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblWorkGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 250px;">
                                                    <asp:Label ID="lblWorkGLNumDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvGlNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGlNum" runat="server" ControlToValidate="rcbGLNumber"
                                    ErrorMessage="Please select GL Num" Display="Dynamic" ForeColor="Red" ValidationGroup="valERMatch"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERGLNum" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                            HeaderText="GL Description" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditERGLDesc" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditERGLDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERPayrollGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CAPTION_401K" FilterControlAltText="Filter CAPTION_401K column"
                            HeaderText="401K Caption" SortExpression="CAPTION_401K" UniqueName="CAPTION_401K"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCaption401k" runat="server" Text='<%# Bind("CAPTION_401K") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6" Width="80%" MaxLength="40"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCaption401k" runat="server" Text='<%# Eval("CAPTION_401K") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CATEGORY_401K" FilterControlAltText="Filter CATEGORY_401K column"
                            HeaderText="401K Category" SortExpression="CATEGORY_401K" UniqueName="CATEGORY_401K"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCategory401k" runat="server" Text='<%# Bind("CATEGORY_401K") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="40" Style="text-transform: uppercase"
                                    TabIndex="7">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCategory401k" runat="server" Text='<%# Eval("CATEGORY_401K") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_1" FilterControlAltText="Filter OPT_REPORT_FIELD_1 column"
                            HeaderText="Opt Report Field 1" SortExpression="OPT_REPORT_FIELD_1" UniqueName="OPT_REPORT_FIELD_1"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField1" runat="server" Text='<%# Bind("OPT_REPORT_FIELD_1") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="8">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField1" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_1") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_2" FilterControlAltText="Filter OPT_REPORT_FIELD_2 column"
                            HeaderText="Opt Report Field 2" SortExpression="OPT_REPORT_FIELD_2" UniqueName="OPT_REPORT_FIELD_2"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField2" runat="server" Text='<%# Bind("OPT_REPORT_FIELD_2") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="9">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField2" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_2") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_3" FilterControlAltText="Filter OPT_REPORT_FIELD_3 column"
                            HeaderText="Opt Report Field 3" SortExpression="OPT_REPORT_FIELD_3" UniqueName="OPT_REPORT_FIELD_3"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField3" runat="server" Text='<%# Bind("OPT_REPORT_FIELD_3") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    TabIndex="10">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField3" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_3") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteERMatch" ConfirmTextFormatString="Are you sure you want to delete this ER Match Code - {0}?"
                            ConfirmTextFields="MATCH_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientMatchHdrs" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_MATCH_HDRS" Include="CLIENT_PAYROLL_GL" OrderBy="it.MATCH_CODE">
                <InsertParameters>
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                    <asp:ControlParameter ControlID="hfPayInfoIdERMatch" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsWorkClientPayrollGL" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableFlattening="False" OrderBy="it.GL_NUMBER" EntitySetName="CLIENT_PAYROLL_GL"
                Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.GL_TYPE='EXPENSE'">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdERMatch" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <table width="100%" style="table-layout: fixed;">
                <tr>
                    <td valign="top" width="60%">
                        <telerik:RadGrid ID="rgRules" runat="server" DataSourceID="edsClientMatchDetails"
                            Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowFilteringByColumn="false" GroupPanelPosition="Top" AllowSorting="True" GridLines="None">
                            <ValidationSettings ValidationGroup="valRules" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgRules_OnGridCreated" OnCommand="rgRules_OnCommand"
                                    OnRowSelecting="rgERMatch_OnRowSelecting" OnRowClick="rgERMatch_OnRowClick" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_MCH_DET_ID,CLI_MCH_HDR_ID"
                                AllowMultiColumnSorting="true" DataSourceID="edsClientMatchDetails" EditMode="InPlace">
                                <CommandItemSettings AddNewRecordText="Add Rules" />
                                <CommandItemTemplate>
                                    <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Rule" CommandName="InitInsert" OnClientClick="return RuleInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Rule" ForeColor="White"
                                                    ToolTip="Add Rule" CommandName="InitInsert" OnClientClick="return RuleInsert_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="70px">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditRules" InsertText="Save"
                                        UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_ORDER column"
                                        HeaderText="Display Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbDisplayOrder" MaxLength="3" Text='<%# Bind("DISPLAY_ORDER") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0" TabIndex="101"
                                                runat="server" Width="80%" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvDisplayOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDisplayOrder" runat="server" ControlToValidate="rntbDisplayOrder"
                                                Display="Dynamic" ErrorMessage="Please enter Display Order" ForeColor="Red" ValidationGroup="valRules"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDisplayOrder" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="RULE_TYPE" FilterControlAltText="Filter RULE_TYPE column"
                                        DataType="System.String" HeaderText="Rule Type" SortExpression="RULE_TYPE" UniqueName="RULE_TYPE"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbRuleType" runat="server" Width="85%" DropDownWidth="100px"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                TabIndex="102" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RULE_TYPE").CurrentFilterValue %>'
                                                AutoPostBackOnFilter="true" OnClientSelectedIndexChanged="TitleChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                    <telerik:RadComboBoxItem runat="server" Text="CALC" Value="CALC" />
                                                    <telerik:RadComboBoxItem runat="server" Text="MAX" Value="MAX" />
                                                    <telerik:RadComboBoxItem runat="server" Text="MIN" Value="MIN" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbRuleType" runat="server">
                                                <script type="text/javascript">
                                                    function TitleChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("RULE_TYPE", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("RULE_TYPE", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbRuleType" runat="server" SelectedValue='<%# Bind("RULE_TYPE") %>'
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                TabIndex="102" Width="80%">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="CALC" Value="CALC" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="MAX" Value="MAX" />
                                                    <telerik:RadComboBoxItem runat="server" Text="MIN" Value="MIN" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvRuleType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvRuleType" runat="server" ControlToValidate="rcbRuleType"
                                                ErrorMessage="Please select Rule Type" Display="Dynamic" ForeColor="Red" ValidationGroup="valRules"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRuleType" runat="server" Text='<%# Eval("RULE_TYPE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIELD_TYPE" FilterControlAltText="Filter FIELD_TYPE column"
                                        HeaderText="Field Type" SortExpression="FIELD_TYPE" UniqueName="FIELD_TYPE" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbFieldType" runat="server" Width="85%" DropDownWidth="180px"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                TabIndex="103" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FIELD_TYPE").CurrentFilterValue %>'
                                                AutoPostBackOnFilter="true" OnClientSelectedIndexChanged="TitleIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_CONTRIB_AMT" Value="EE_CONTRIB_AMT" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_GROSS_PAY" Value="EE_GROSS_PAY" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_REMAINING_AMT" Value="EE_REMAINING_AMT" />
                                                    <telerik:RadComboBoxItem runat="server" Text="YTD_MATCH" Value="YTD_MATCH" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbFieldType" runat="server">
                                                <script type="text/javascript">
                                                    function TitleIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("FIELD_TYPE", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("FIELD_TYPE", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbFieldType" runat="server" SelectedValue='<%# Bind("FIELD_TYPE") %>'
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith" Width="90%"
                                                DropDownWidth="200px" OnClientKeyPressing="OnClientKeyPressing" TabIndex="103">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_CONTRIB_AMT" Value="EE_CONTRIB_AMT"
                                                        Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_GROSS_PAY" Value="EE_GROSS_PAY" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EE_REMAINING_AMT" Value="EE_REMAINING_AMT" />
                                                    <telerik:RadComboBoxItem runat="server" Text="YTD_MATCH" Value="YTD_MATCH" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvFieldType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFieldType" runat="server" ControlToValidate="rcbFieldType"
                                                ErrorMessage="Please select Field Type" Display="Dynamic" ForeColor="Red" ValidationGroup="valRules"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFieldType" runat="server" Text='<%# Eval("FIELD_TYPE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PERCENTAGE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTAGE column"
                                        HeaderText="Percentage" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbPercentage" Text='<%# Bind("PERCENTAGE") %>' NumberFormat-DecimalDigits="2"
                                                TabIndex="104" runat="server" MaxLength="6" Width="80%" NumberFormat-GroupSeparator=""
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvPercentage" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvPercentage" runat="server" ControlToValidate="rntbPercentage"
                                                Display="Dynamic" ErrorMessage="Please enter Percentage" ForeColor="Red" ValidationGroup="valRules"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPercentage" runat="server" Text='<%#string.Format("{0:n2}", Eval("PERCENTAGE")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Display Order - {0}?"
                                        ConfirmTextFields="DISPLAY_ORDER" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteRules">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientMatchDetails" runat="server" DefaultContainerName="PayDedERMatchEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_MATCH_DETAILS" OrderBy="it.DISPLAY_ORDER">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgERMatch" Name="CLI_MCH_HDR_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                    </td>
                    <td valign="top" width="40%">
                        <telerik:RadGrid ID="rgYTDLimits" runat="server" DataSourceID="edsYTDLimits" GroupPanelPosition="Top"
                            Width="100%" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowSorting="true" AllowAutomaticUpdates="True" AllowFilteringByColumn="false">
                            <ValidationSettings ValidationGroup="valYTDLimits" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgYTDLimits_OnGridCreated" OnCommand="rgYTDLimits_OnCommand"
                                    OnRowSelecting="rgERMatch_OnRowSelecting" OnRowClick="rgERMatch_OnRowClick" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_MCH_YTD_LMT_ID,TAX_YEAR"
                                DataSourceID="edsYTDLimits" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add YTD Limits" />
                                <CommandItemTemplate>
                                    <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add YTD Limit" CommandName="InitInsert" OnClientClick="return YTDLimitsInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add YTD Limit" ForeColor="White"
                                                    ToolTip="Add YTD Limit" CommandName="InitInsert" OnClientClick="return YTDLimitsInsert_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="70px">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditYTDLimits"
                                        InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_YEAR" DataType="System.Int16" FilterControlAltText="Filter TAX_YEAR column"
                                        HeaderText="Year" SortExpression="TAX_YEAR" UniqueName="TAX_YEAR" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <InsertItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbYear" MaxLength="4" TabIndex="201" Text='<%# Bind("TAX_YEAR") %>'
                                                NumberFormat-DecimalDigits="0" runat="server" Width="80%" NumberFormat-GroupSeparator=""
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvYear" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                                                Display="Dynamic" ErrorMessage="Please enter Year" ForeColor="Red" ValidationGroup="valYTDLimits"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblEditYear" runat="server" Text='<%# Eval("TAX_YEAR") %>' SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblYear" runat="server" Text='<%# Eval("TAX_YEAR") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="30%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MAX_LIMIT_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter MAX_LIMIT_AMOUNT column" HeaderText="Max Limit Amt"
                                        SortExpression="MAX_LIMIT_AMOUNT" UniqueName="MAX_LIMIT_AMOUNT" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbMaxLimitAmt" Text='<%# Bind("MAX_LIMIT_AMOUNT") %>'
                                                MaxLength="10" NumberFormat-DecimalDigits="2" TabIndex="202" runat="server" Width="80%"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblrfvMaxLimitAmt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvMaxLimitAmt" runat="server" ControlToValidate="rntbMaxLimitAmt"
                                                Display="Dynamic" ErrorMessage="Please enter Max Limit Amt" ForeColor="Red" ValidationGroup="valYTDLimits"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMaxLimitAmt" runat="server" Text='<%#string.Format("{0:n2}",  Eval("MAX_LIMIT_AMOUNT")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteYTDLimits" ConfirmTextFormatString="Are you sure you want to delete this Year - {0}?"
                                        ConfirmTextFields="TAX_YEAR">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsYTDLimits" runat="server" DefaultContainerName="PayDedERMatchEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_MATCH_YTD_LIMITS" OrderBy="it.TAX_YEAR DESC">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgERMatch" Name="CLI_MCH_HDR_ID" DbType="Int32"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfSaveERChanges" runat="server" />
        </td>
    </tr>
</table>
