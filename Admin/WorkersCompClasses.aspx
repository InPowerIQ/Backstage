<%@ Page Language="VB" AutoEventWireup="false" CodeFile="WorkersCompClasses.aspx.vb"
    Inherits="Admin_WorkersCompClasses" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmWorkersCompClasses" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmWorkersCompClasses" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpWorkersCompClasses" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramWorkersCompClasses" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgWorkersCompClasses">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgWorkersCompClasses" LoadingPanelID="ralpWorkersCompClasses" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbWorkersCompClasses" runat="server">
            <script type="text/javascript">
                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgWorkersCompClasses_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 150;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgWorkersCompClasses").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgWorkersCompClasses").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgWorkersCompClasses_OnGridCreated($find("<%= rgWorkersCompClasses.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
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
        <telerik:RadGrid ID="rgWorkersCompClasses" runat="server" AllowAutomaticDeletes="True"
            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
            AllowSorting="True" DataSourceID="edsWorkersCompClasses" GroupPanelPosition="Top"
            ResolvedRenderMode="Classic" Width="100%">
            <ValidationSettings ValidationGroup="vgWorkCompClass" />
            <ClientSettings>
                <ClientEvents OnGridCreated="rgWorkersCompClasses_OnGridCreated" />
                <Selecting AllowRowSelect="true" />
                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
            </ClientSettings>
            <MasterTableView AllowSorting="true" AutoGenerateColumns="False" EditMode="InPlace"
                AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="WRK_COMP_ID"
                DataSourceID="edsWorkersCompClasses">
                <CommandItemSettings AddNewRecordText=" Add Workers Comp Class" />
                <CommandItemTemplate>
                    <table width="100%">
                        <tr>
                            <td>
                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                    ToolTip="Add Workers Comp Class" CommandName="InitInsert" />
                            </td>
                            <td style="white-space: nowrap">
                                <asp:LinkButton ID="lnkWorkersCompClass" runat="server" Text="Add Workers Comp Class"
                                    ToolTip="Add Workers Comp Class" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                            </td>
                            <td align="right" width="95%" style="white-space: nowrap">
                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                </asp:LinkButton>
                            </td>
                            <td align="right" width="95%" style="white-space: nowrap">
                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                </asp:LinkButton>
                            </td>
                            <td align="right" style="white-space: nowrap;" width="95%">
                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                            </td>
                        </tr>
                    </table>
                </CommandItemTemplate>
                <Columns>
                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditWorkersCompClasses">
                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                    </telerik:GridEditCommandColumn>
                    <telerik:GridTemplateColumn DataField="WRK_COMP_CODE" FilterControlAltText="Filter WRK_COMP_CODE column"
                        HeaderText="Work Comp Code" SortExpression="WRK_COMP_CODE" UniqueName="WRK_COMP_CODE"
                        AllowSorting="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                        AutoPostBackOnFilter="true">
                        <EditItemTemplate>
                            <telerik:RadTextBox ID="rtbWrkCompCode" runat="server" Text='<%# Bind("WRK_COMP_CODE") %>'
                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10" Width="80%" TabIndex="1"
                                Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandWorkCompCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvWorkCompCode" runat="server" ControlToValidate="rtbWrkCompCode"
                                Display="Dynamic" ErrorMessage="Please enter Work Comp Code" ForeColor="Red"
                                ValidationGroup="vgWorkCompClass"></asp:RequiredFieldValidator>
                        </EditItemTemplate>
                        <ItemTemplate>
                            <asp:Label ID="lblWrkCompCode" runat="server" Text='<%# Eval("WRK_COMP_CODE") %>'
                                SkinID="NoBold"></asp:Label>
                        </ItemTemplate>
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                        <EditItemTemplate>
                            <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="2" Width="90%"
                                Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgWorkCompClass"></asp:RequiredFieldValidator>
                        </EditItemTemplate>
                        <ItemTemplate>
                            <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                        </ItemTemplate>
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" HeaderText="Taxable?" SortExpression="TAXABLE_FLAG"
                        UniqueName="TAXABLE_FLAG" AllowFiltering="true">
                        <EditItemTemplate>
                            <asp:CheckBox ID="cbTaxable_Flag" runat="server" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                Width="30%" TabIndex="3" />
                        </EditItemTemplate>
                        <InsertItemTemplate>
                            <asp:CheckBox ID="cbTaxable_Flag" runat="server" Checked="false" TabIndex="3" />
                        </InsertItemTemplate>
                        <ItemTemplate>
                            <asp:CheckBox ID="cbTaxable_Flag" runat="server" Enabled="false" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>' />
                        </ItemTemplate>
                        <FilterTemplate>
                            <telerik:RadComboBox ID="rcbTaxableflag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                OnClientSelectedIndexChanged="rcbTaxableflag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                </Items>
                            </telerik:RadComboBox>
                            <telerik:RadScriptBlock ID="rsbTaxableFlag" runat="server">
                                <script type="text/javascript">
                                    function rcbTaxableflag_OnClientSelectedIndexChanged(sender, args) {
                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                        if (args.get_item().get_value() == "All")
                                            tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                        else
                                            tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "EqualTo");

                                    }
                                </script>
                            </telerik:RadScriptBlock>
                        </FilterTemplate>
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" HeaderText="Employer Contrib?"
                        SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG" AllowFiltering="true">
                        <EditItemTemplate>
                            <asp:CheckBox ID="cbEmployer_Contrib_Flag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>' TabIndex="4"
                                Width="30%" />
                        </EditItemTemplate>
                        <InsertItemTemplate>
                            <asp:CheckBox ID="cbEmployer_Contrib_Flag" runat="server" Checked="false" TabIndex="4"/>
                        </InsertItemTemplate>
                        <ItemTemplate>
                            <asp:CheckBox ID="cbEmployer_Contrib_Flag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>' />
                        </ItemTemplate>
                        <FilterTemplate>
                            <telerik:RadComboBox ID="rcbEmployerFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                OnClientSelectedIndexChanged="rcbEmployerFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                </Items>
                            </telerik:RadComboBox>
                            <telerik:RadScriptBlock ID="rsbEmployerFlag" runat="server">
                                <script type="text/javascript">
                                    function rcbEmployerFlag_OnClientSelectedIndexChanged(sender, args) {
                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                        if (args.get_item().get_value() == "All")
                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                        else
                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");

                                    }
                                </script>
                            </telerik:RadScriptBlock>
                        </FilterTemplate>
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                        HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                        AllowFiltering="true">
                        <EditItemTemplate>
                            <asp:CheckBox ID="cbEmployee_Contrib_Flag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>' TabIndex="5"/>
                        </EditItemTemplate>
                        <InsertItemTemplate>
                            <asp:CheckBox ID="cbEmployee_Contrib_Flag" runat="server" Checked="false" TabIndex="5"/>
                        </InsertItemTemplate>
                        <ItemTemplate>
                            <asp:CheckBox ID="cbEmployee_Contrib_Flag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>' />
                        </ItemTemplate>
                        <FilterTemplate>
                            <telerik:RadComboBox ID="rcbEmployeeFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                OnClientSelectedIndexChanged="rcbEmployeeFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                </Items>
                            </telerik:RadComboBox>
                            <telerik:RadScriptBlock ID="rsbEmployeeFlag" runat="server">
                                <script type="text/javascript">
                                    function rcbEmployeeFlag_OnClientSelectedIndexChanged(sender, args) {
                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                        if (args.get_item().get_value() == "All")
                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                        else
                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");

                                    }
                                </script>
                            </telerik:RadScriptBlock>
                        </FilterTemplate>
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="DRAFT_FLAG" FilterControlAltText="Filter DRAFT_FLAG column"
                        HeaderText="Draft?" SortExpression="DRAFT_FLAG" UniqueName="DRAFT_FLAG" AllowFiltering="true">
                        <EditItemTemplate>
                            <asp:CheckBox ID="cbDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>' TabIndex="6"/>
                        </EditItemTemplate>
                        <InsertItemTemplate>
                            <asp:CheckBox ID="cbDraftFlag" runat="server" Checked="false" TabIndex="6"/>
                        </InsertItemTemplate>
                        <ItemTemplate>
                            <asp:CheckBox ID="cbDraftFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>' />
                        </ItemTemplate>
                        <FilterTemplate>
                            <telerik:RadComboBox ID="rcbDraftFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue %>'
                                OnClientSelectedIndexChanged="rcbDraftFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                </Items>
                            </telerik:RadComboBox>
                            <telerik:RadScriptBlock ID="rsDraftFlag" runat="server">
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
                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridTemplateColumn DataField="WY_WC_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WY_WC_TAX_RATE column" HeaderText="WY Tax Rate"
                            SortExpression="WY_WC_TAX_RATE" UniqueName="WY_WC_TAX_RATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwywctaxrate" MaxLength="9" Text='<%# Bind("WY_WC_TAX_RATE") %>'
                                    TabIndex="9" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwywctaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WY_WC_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WA_LI_EE_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WA_LI_EE_TAX_RATE column" HeaderText="WA L&I Employee Tax Rate"
                            SortExpression="WA_LI_EE_TAX_RATE" UniqueName="WA_LI_EE_TAX_RATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwalieetaxrate" MaxLength="9" Text='<%# Bind("WA_LI_EE_TAX_RATE") %>'
                                    TabIndex="10" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwalieetaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WA_LI_EE_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WA_LI_ER_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WA_LI_ER_TAX_RATE column" HeaderText="WA L&I Employer Tax Rate" SortExpression="WA_LI_ER_TAX_RATE"
                            UniqueName="WA_LI_ER_TAX_RATE" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwaliertaxrate" MaxLength="9" Text='<%# Bind("WA_LI_ER_TAX_RATE") %>'
                                    TabIndex="11" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwaliertaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WA_LI_ER_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Workers Comp Class - {0}?"
                        ConfirmTextFields="WRK_COMP_CODE" FilterControlAltText="Filter delete Workers Comp Classes"
                        UniqueName="DeleteWorkersCompClasses">
                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                    </telerik:GridButtonColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid>
        <asp:EntityDataSource ID="edsWorkersCompClasses" runat="server" EnableDelete="true"
            OrderBy="it.WRK_COMP_CODE" EnableInsert="true" EnableUpdate="true" DefaultContainerName="AdminPayrollCycleEntities"
            EnableFlattening="False" EntitySetName="WORKERS_COMP_CLASS">
            <InsertParameters>
                <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
