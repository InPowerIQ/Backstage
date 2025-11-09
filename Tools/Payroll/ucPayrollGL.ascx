<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollGL.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollGL" %>
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">



        var AllowRowSelect = "Y";
        var SelectedIndex;
        var browserWinHeight;

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function radgrid_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function radgrid_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfSaveGLChanges.ClientID%>").value == "yes") {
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
            if (document.getElementById("<%= hfPayInfoIdGL.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfSaveGLChanges.ClientID %>").value == "yes") {
                alert("Please Save or Cancel the changes");
                return false;
            }
        }

        function rgSplGL_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveGLChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valSpecialGL")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgGL_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveGLChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                }
            }

            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("valPayrollGL")) {
                    args.set_cancel(true);
                }
            }

            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgGL_OnGridCreated(sender, args) {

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
            var scrollArea = $find("<%= rgGL.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.3;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgGL.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgGL.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgGL.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgGL.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgGL.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgGL.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgGL.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgSpecialGLforReporting_OnGridCreated(sender, args) {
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
            var scrollArea = $find("<%= rgSpecialGLforReporting.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.3;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgSpecialGLforReporting.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgSpecialGLforReporting.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgSpecialGLforReporting.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgSpecialGLforReporting.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgSpecialGLforReporting.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgSpecialGLforReporting.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgSpecialGLforReporting.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rcbGLCategory_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbGLCategory", "lblGLCategoryDscription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblCategoryDescription").innerHTML;
            }

        }


        function rcbGLCategory_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbGLCategory", "lblGLCategoryDscription")).innerHTML = "";
            }
        }

        function rcbERLiability_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbERLiability", "lblERLiabilityGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblERGLDescription").innerHTML;

            }
        }

        function rcbERLiability_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbERLiability", "lblERLiabilityGLDescription")).innerHTML = "";
            }
        }

        function cvLocation_ClientValidationFunction(sender, args) {
            var rcbLocation = $find(sender.id.replace("cvLocation", "rcbLocation"));
            var rcbWorksite = $find(sender.id.replace("cvLocation", "rcbWorksite"));
            var rcbCostCenter = $find(sender.id.replace("cvLocation", "rcbCostCenter"));

            if ((rcbLocation.get_value() == "") && (rcbWorksite.get_value() == "") && (rcbCostCenter.get_value() == "")) {
                sender.innerHTML = "Please select Location or Worksite or Cost Center";
                rgSpecialGLforReporting_OnGridCreated($find("<%= rgSpecialGLforReporting.ClientID %>"), '');
                args.IsValid = false;
                return false;
            }
        }


        function rbtnCopyDefaultGL_OnClientClicking(sender, args) {
            if (document.getElementById("<%= hfSaveGLChanges.ClientID %>").value == "yes") {
                alert("Please Save or Cancel the changes");
                args.set_cancel(true);
            }
        }

        
    </script>
</telerik:RadScriptBlock>
<table id="tblPayrollGL" runat="server">
    <tr>
        <td>
            <table id="tblGL" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgGL" runat="server" DataSourceID="edsClientPayrollGl" CellSpacing="0"
                            GridLines="None" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="true">
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgGL_OnGridCreated" OnCommand="rgGL_OnCommand" OnRowClick="radgrid_OnRowClick"
                                    OnRowSelecting="radgrid_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valPayrollGL" />
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_GL_ID,CLIENT_PAY_INFO_ID"
                                AllowMultiColumnSorting="true" DataSourceID="edsClientPayrollGl" CommandItemDisplay="Top"
                                EditMode="InPlace">
                                <CommandItemSettings AddNewRecordText="Add GL" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add GL" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add GL" ForeColor="White"
                                                    ToolTip="Add GL" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditGl" InsertText="Save"
                                        UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="GL_TYPE" FilterControlAltText="Filter GL_TYPE column"
                                        HeaderText="GL Type" SortExpression="GL_TYPE" UniqueName="GL_TYPE" FilterControlWidth="80%"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbGLType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GL_TYPE").CurrentFilterValue %>'
                                                TabIndex="1" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbGLType_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="EXPENSE" Value="EXPENSE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="LIABILITY" Value="LIABILITY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbGLType" runat="server">
                                                <script type="text/javascript">
                                                    function rcbGLType_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("GL_TYPE", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("GL_TYPE", args.get_item().get_value(), "EqualTo");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbGLType" runat="server" Width="100px" EmptyMessage="Select"
                                                SelectedValue='<%# Bind("GL_TYPE") %>' TabIndex="1" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="EXPENSE" Value="EXPENSE" />
                                                    <telerik:RadComboBoxItem runat="server" Text="LIABILITY" Value="LIABILITY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvGLType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLType" runat="server" ControlToValidate="rcbGLType"
                                                Display="Dynamic" ErrorMessage="Please select GL Type" ForeColor="Red" ValidationGroup="valPayrollGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLType" runat="server" Text='<%# Eval("GL_TYPE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GL_NUMBER" FilterControlAltText="Filter GL_NUMBER column"
                                        CurrentFilterFunction="StartsWith" HeaderText="GL Number" SortExpression="GL_NUMBER"
                                        UniqueName="GL_NUMBER" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbGLNumber" runat="server" Text='<%# Bind("GL_NUMBER") %>'
                                                TabIndex="2" MaxLength="20" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rtbGLNumber"
                                                Display="Dynamic" ErrorMessage="Please enter GL Number" ForeColor="Red" ValidationGroup="valPayrollGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLNumber" runat="server" Text='<%# Eval("GL_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbGLDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                MaxLength="60" TabIndex="3" Width="90%" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvGLDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLDescription" runat="server" ControlToValidate="rtbGLDescription"
                                                Display="Dynamic" ErrorMessage="Please enter GL Description" ForeColor="Red"
                                                ValidationGroup="valPayrollGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_GL_CATEGORY.CATEGORY_CODE" FilterControlAltText="Filter CLIENT_GL_CATEGORY.CATEGORY_CODE column"
                                        HeaderText="Category" SortExpression="CLIENT_GL_CATEGORY.CATEGORY_CODE" UniqueName="CLIENT_GL_CATEGORY.CATEGORY_CODE"
                                        FilterControlWidth="80%" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbGLCategory" runat="server" DataTextField="CATEGORY_CODE"
                                                AppendDataBoundItems="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" AllowCustomText="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                SelectedValue='<%# Bind("GL_CATEGORY_ID") %>' DataValueField="GL_CATEGORY_ID"
                                                TabIndex="4" Width="90%" DataSourceID="edsClentGLCategory" DropDownWidth="400px"
                                                OnClientDropDownClosed="rcbGLCategory_OnClientDropDownClosed" EmptyMessage="Select"
                                                OnClientSelectedIndexChanged="rcbGLCategory_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 200px;" align="left">
                                                                <asp:Label ID="lblHdrCategoryCode" runat="server" Text="Category Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px;" align="left">
                                                                <asp:Label ID="lblHdrCategoryDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 200px;">
                                                                <asp:Label ID="lblCategoryCode" runat="server" SkinID="NoBold" Text='<%# Eval("CATEGORY_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 200px;">
                                                                <asp:Label ID="lblCategoryDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                            <td style="display: none;">
                                                                <asp:Label ID="lblGLID" runat="server" Text='<%# Eval("GL_CATEGORY_ID") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvGLCategory" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLCategory" runat="server" ControlToValidate="rcbGLCategory"
                                                Display="Dynamic" ErrorMessage="Please select Category" ForeColor="Red" ValidationGroup="valPayrollGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGLCategory" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.CATEGORY_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL2.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL2.GL_NUMBER column"
                                        HeaderText="ER Liability" SortExpression="CLIENT_PAYROLL_GL2.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL2.GL_NUMBER"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbERLiability" runat="server" DataTextField="GL_NUMBER"
                                                SelectedValue='<%# Bind("ER_LIABILITY_PAY_GL_ID") %>' AllowCustomText="true"
                                                HighlightTemplatedItems="true" DataValueField="PAY_GL_ID" DataSourceID="edsClientPayrollGlLiability"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbERLiability_OnClientDropDownClosed"
                                                DropDownWidth="500px" EmptyMessage="Select" TabIndex="5" OnClientSelectedIndexChanged="rcbERLiability_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table style="table-layout: fixed;">
                                                        <tr>
                                                            <td style="width: 150px; vertical-align: top">
                                                                <asp:Label ID="lblHdrERGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; vertical-align: top">
                                                                <asp:Label ID="lblHdrERGLType" runat="server" Text="GL Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px; vertical-align: top">
                                                                <asp:Label ID="lblHdrERGLDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style="table-layout: fixed;">
                                                        <tr>
                                                            <td style="width: 150px; vertical-align: top">
                                                                <asp:Label ID="lblERGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                            </td>
                                                            <td  style="width: 100px; vertical-align: top;">
                                                                <asp:Label ID="lblERGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 250px; vertical-align: top">
                                                                <asp:Label ID="lblERGLDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblERLiability" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL2.GL_NUMBER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_GL_CATEGORY.DESCRIPTION" FilterControlAltText="Filter CLIENT_GL_CATEGORY.DESCRIPTION column"
                                        HeaderText="Description" SortExpression="CLIENT_GL_CATEGORY.DESCRIPTION" UniqueName="CLIENT_GL_CATEGORY.DESCRIPTION"
                                        FilterControlWidth="80%" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblGLCategoryDscription" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblGLCategoryDscription" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCategoryDscription" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL2.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL2.DESCRIPTION column"
                                        HeaderText="ER Liability Description" SortExpression="CLIENT_PAYROLL_GL2.DESCRIPTION"
                                        FilterControlWidth="80%" UniqueName="CLIENT_PAYROLL_GL2.DESCRIPTION" AndCurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblERLiabilityGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL2.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblERLiabilityGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblERLiabilityDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL2.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteGl" ConfirmTextFormatString="Are you sure you want to delete this GL Type - {0}?"
                                        ConfirmTextFields="GL_TYPE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientPayrollGlLiability" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableFlattening="False" OrderBy="it.GL_NUMBER" EntitySetName="CLIENT_PAYROLL_GL"
                            Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.gl_type='LIABILITY'">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdGL" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClentGLCategory" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableFlattening="False" EntitySetName="CLIENT_GL_CATEGORY" OrderBy="it.CATEGORY_CODE">
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClientPayrollGl" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_PAYROLL_GL" Include="CLIENT_GL_CATEGORY,CLIENT_PAYROLL_GL2"
                            OrderBy="it.gl_type,it.CLIENT_GL_CATEGORY.CATEGORY_CODE,it.GL_NUMBER">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdGL" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                            <InsertParameters>
                                <asp:Parameter Name="ER_LIABILITY_PAY_GL_ID" DbType="Int32" />
                                <asp:ControlParameter ControlID="hfPayInfoIdGL" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdGL" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
            <table width="100%" style="table-layout: fixed;">
                <tr>
                    <td width="100%" align="right" height="30px">
                        <telerik:RadButton ID="rbtnCopyDefaultGL" runat="server" Text="Copy Default GL" OnClientClicking="rbtnCopyDefaultGL_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgSpecialGLforReporting" runat="server" DataSourceID="edsClientSpecialGL"
                            AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                            AllowSorting="true" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True">
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgSpecialGLforReporting_OnGridCreated" OnCommand="rgSplGL_OnCommand"
                                    OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="valSpecialGL" />
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_SPECIAL_GL_ID" DataSourceID="edsClientSpecialGL"
                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace">
                                <CommandItemSettings AddNewRecordText="Add Special GL for Reporting" />
                                <CommandItemTemplate>
                                    <table id="tblCommandtemplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Special GL for Reporting" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Special GL for Reporting"
                                                    ToolTip="Add Special GL for Reporting" ForeColor="White" CommandName="InitInsert"
                                                    OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSpecialGl"
                                        InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.REP_LOC_CODE" FilterControlAltText="Filter REPORTING_LOCATIONS.REP_LOC_CODE column"
                                        HeaderText="Location" SortExpression="REPORTING_LOCATIONS.REP_LOC_CODE" UniqueName="REPORTING_LOCATIONS.REP_LOC_CODE"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbLocation" runat="server" DataTextField="REP_LOC_CODE"
                                                AllowCustomText="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                SelectedValue='<%# Bind("REP_LOC_ID") %>' DataValueField="REP_LOC_ID" DataSourceID="edsReportingLocation"
                                                DropDownWidth="480px" EmptyMessage="Select" TabIndex="1" Width="80%">
                                                <HeaderTemplate>
                                                    <table style="table-layout: fixed;">
                                                        <tr>
                                                            <td style="width: 200px; vertical-align:top">
                                                                <asp:Label ID="lblHdrLocation" runat="server" Text="Location"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px; vertical-align:top">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style="table-layout: fixed;">
                                                        <tr>
                                                            <td  style="width: 200px; vertical-align:top">
                                                                <asp:Label ID="lblLocation" runat="server" SkinID="NoBold" Text='<%# Eval("REP_LOC_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td  style="width: 250px; vertical-align:top">
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <br />
                                            <asp:CustomValidator ID="cvLocation" runat="server" ControlToValidate="rcbLocation"
                                                ErrorMessage="Please select Location or Worksite or Cost Center" ClientValidationFunction="cvLocation_ClientValidationFunction"
                                                Display="Dynamic" ValidationGroup="valSpecialGL" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblgl" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_WORK_SITES.WORK_SITE_CODE" FilterControlAltText="Filter CLIENT_WORK_SITES.WORK_SITE_CODE column"
                                        HeaderText="Worksite" SortExpression="CLIENT_WORK_SITES.WORK_SITE_CODE" UniqueName="CLIENT_WORK_SITES.WORK_SITE_CODE"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbWorksite" runat="server" DataTextField="WORK_SITE_CODE"
                                                AllowCustomText="true" HighlightTemplatedItems="true" Filter="StartsWith" SelectedValue='<%# Bind("CLIENT_WORK_SITE_ID") %>'
                                                DataValueField="CLIENT_WORK_SITE_ID" ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsClientWorkSiteView"
                                                DropDownWidth="250px" EmptyMessage="Select" Width="80%" TabIndex="2">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrWorkSite" runat="server" Text="Work Site"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px;" align="left">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblLocation" runat="server" SkinID="NoBold" Text='<%# Eval("WORK_SITE_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblWorksite" runat="server" Text='<%# Eval("CLIENT_WORK_SITES.WORK_SITE_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_COST_CENTERS.COST_CENTER_CODE" FilterControlAltText="Filter CLIENT_COST_CENTERS.COST_CENTER_CODE column"
                                        HeaderText="Cost Center" SortExpression="CLIENT_COST_CENTERS.COST_CENTER_CODE"
                                        UniqueName="CLIENT_COST_CENTERS.COST_CENTER_CODE" FilterControlWidth="80%" AutoPostBackOnFilter="True"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCostCenter" runat="server" DataTextField="COST_CENTER_CODE"
                                                AllowCustomText="true" HighlightTemplatedItems="true" Filter="StartsWith" SelectedValue='<%# Bind("CLIENT_COST_CENTER_ID") %>'
                                                DataValueField="CLIENT_COST_CENTER_ID" ChangeTextOnKeyBoardNavigation="true"
                                                DataSourceID="sdsClientCostCenterView" DropDownWidth="250px" EmptyMessage="Select"
                                                Width="80%" TabIndex="3">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrCostCenter" runat="server" Text="Cost Center"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px;" align="left">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblCostCenter" runat="server" SkinID="NoBold" Text='<%# Eval("COST_CENTER_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCostCenter" runat="server" Text='<%# Eval("CLIENT_COST_CENTERS.COST_CENTER_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GL_NUMBER" FilterControlAltText="Filter GL_NUMBER column"
                                        HeaderText="GL" SortExpression="GL_NUMBER" UniqueName="GL_NUMBER" FilterControlWidth="80%"
                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbSpecialGLNumber" runat="server" Text='<%# Bind("GL_NUMBER") %>'
                                                TabIndex="4" MaxLength="20" Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rtbSpecialGLNumber"
                                                Display="Dynamic" ErrorMessage="Please enter GL " ForeColor="Red" ValidationGroup="valSpecialGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSpecialGLNumber" runat="server" Text='<%# Eval("GL_NUMBER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbSpecialGLDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                TabIndex="5" MaxLength="60" Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvSpecialGLDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvSpecialGLDescription" runat="server" ControlToValidate="rtbSpecialGLDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valSpecialGL"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSpecialGLDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="DeleteSpecialGl" ConfirmTextFormatString="Are you sure you want to delete this Location - {0}?"
                                        ConfirmTextFields="REPORTING_LOCATIONS.REP_LOC_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsReportingLocation" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableFlattening="False" EntitySetName="REPORTING_LOCATIONS" Where="it.GRP_ID=@GRP_ID"
                            OrderBy="it.REP_LOC_CODE">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfGrpIDGL" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsClientSpecialGL" runat="server" DefaultContainerName="PayLegalGLEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            OrderBy="it.GL_NUMBER" EntitySetName="CLIENT_SPECIAL_GL" Include="CLIENT_COST_CENTERS,REPORTING_LOCATIONS,CLIENT_WORK_SITES">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgGL" Name="PAY_GL_ID" DbType="Int32" PropertyName="SelectedValue" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="rgGL" Name="PAY_GL_ID" DbType="Int32" PropertyName="SelectedValue" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsClientCostCenterView" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT CLIENT_COST_CENTER_ID
                                                                           , COST_CENTER_CODE
                                                                           , DESCRIPTION
                                                                    FROM 
                                                                          CLIENT_COST_CENTER_VIEW 
                                                                    WHERE 
                                                                          GRP_ID=:P_GRP_ID
                                                                    ORDER BY   
                                                                           COST_CENTER_CODE">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfGrpIDGL" Name="P_GRP_ID" DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsClientWorkSiteView" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT CLIENT_WORK_SITE_ID
                                                                           , WORK_SITE_CODE
                                                                           , DESCRIPTION
                                                                    FROM 
                                                                          CLIENT_WORK_SITE_VIEW 
                                                                    WHERE 
                                                                          GRP_ID=:P_GRP_ID
                                                                    ORDER BY
                                                                            WORK_SITE_CODE">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfGrpIDGL" Name="P_GRP_ID" DbType="Int32" PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfSaveGLChanges" runat="server" />
            <asp:HiddenField ID="hfPayInfoIdGL" runat="server" />
            <asp:HiddenField ID="hfGrpIDGL" runat="server" />
        </td>
    </tr>
</table>
