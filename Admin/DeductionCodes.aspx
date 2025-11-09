<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DeductionCodes.aspx.vb"
    Inherits="Admin_DeductionCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmDeductionCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmDeductionCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDeductionCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramDeductionCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblDeductionCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblDeductionCodes" LoadingPanelID="ralpDeductionCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbDeductionCodes" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgDeductionCodes_OnGridCreated(sender, args) {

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
                    var otherCtrlHt = 200;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgDeductionCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgDeductionCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgDeductionCodes_OnGridCreated($find("<%= rgDeductionCodes.ClientID%>"), ' ');
                }

                function rcbGLAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        var lblGLDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblDescription").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbGLAccount", "lblInsGLDescription")).innerHTML = lblGLDescription;
                    }
                }

                function rcbCategory_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item().get_text() == "AFTER_TAX") {
                        document.getElementById(sender.get_id().replace("rcbCategory", "cbInOutDedFlag")).disabled = false;
                    }
                    else {
                        document.getElementById(sender.get_id().replace("rcbCategory", "cbInOutDedFlag")).disabled = true;
                        document.getElementById(sender.get_id().replace("rcbCategory", "cbInOutDedFlag")).checked = false;
                    }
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
        <table id="tblDeductionCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgDeductionCodes" runat="server" DataSourceID="edsDeductionCodes"
                        AllowSorting="True" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valDeductionCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgDeductionCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="DEDUCTION_ID,DEDUCTION_CATEGORY" DataSourceID="edsDeductionCodes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Deduction Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Deduction Code" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Deduction Code" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditDeductionCodes"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DEDUCTION_CODE" FilterControlAltText="Filter DEDUCTION_CODE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Deduction Code"
                                    SortExpression="DEDUCTION_CODE" UniqueName="DEDUCTION_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDeductionCode" runat="server" MaxLength="10" TabIndex="1"
                                            Text='<%# Bind("DEDUCTION_CODE") %>' Width="80%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDeductionCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDeductionCode" runat="server" ControlToValidate="rtbDeductionCode"
                                            Display="Dynamic" ErrorMessage="Please enter Deduction Code" ForeColor="Red"
                                            ValidationGroup="valDeductionCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDeductionCode" runat="server" Text='<%# Eval("DEDUCTION_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="True" />
                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="2"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" Width="80%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valDeductionCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="True" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEDUCTION_CATEGORY" FilterControlAltText="Filter DEDUCTION_CATEGORY column"
                                    AutoPostBackOnFilter="true" HeaderText="Category" SortExpression="DEDUCTION_CATEGORY"
                                    UniqueName="DEDUCTION_CATEGORY" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCategory" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEDUCTION_CATEGORY").CurrentFilterValue %>'
                                            Filter="StartsWith" MarkFirstMatch="true" Width="90%" OnClientSelectedIndexChanged="rcbCategory_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="AFTER_TAX" Value="AFTER_TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="125" Value="125" />
                                                <telerik:RadComboBoxItem runat="server" Text="SAVINGS" Value="SAVINGS" />
                                                <telerik:RadComboBoxItem runat="server" Text="AFT_TAX_SAVINGS" Value="AFTTAX_SAV" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCategory" runat="server">
                                            <script type="text/javascript">
                                                function rcbCategory_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("DEDUCTION_CATEGORY", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("DEDUCTION_CATEGORY", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbCategory" runat="server" SelectedValue='<%# Bind("DEDUCTION_CATEGORY") %>'
                                            MarkFirstMatch="true" Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                            TabIndex="3" Width="90%" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbCategory_OnClientSelectedIndexChanged" >
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="AFTER_TAX" Value="AFTER_TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="125" Value="125" />
                                                <telerik:RadComboBoxItem runat="server" Text="SAVINGS" Value="SAVINGS" />
                                                <telerik:RadComboBoxItem runat="server" Text="AFT_TAX_SAVINGS" Value="AFTTAX_SAV" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rcbCategory"
                                            Display="Dynamic" ErrorMessage="Please select Category" ForeColor="Red" ValidationGroup="valDeductionCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCategory" runat="server" Text='<%# IIf(Eval("DEDUCTION_CATEGORY")="AFTER_TAX","AFTER_TAX",IIf(Eval("DEDUCTION_CATEGORY")="125","125",IIf(Eval("DEDUCTION_CATEGORY")="SAVINGS","SAVINGS","AFT_TAX_SAVINGS"))) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="180px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEDUCTION_PRIORITY" DataType="System.Int16"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter DEDUCTION_PRIORITY column"
                                    HeaderText="Deduction Priority" SortExpression="DEDUCTION_PRIORITY" UniqueName="DEDUCTION_PRIORITY"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDeductionPriority" MaxLength="3" runat="server"
                                            NumberFormat-DecimalDigits="0" Text='<%# Bind("DEDUCTION_PRIORITY") %>' TabIndex="4"
                                            Type="Number" Width="80%" NumberFormat-GroupSeparator="" Style="text-align: right;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandDeductionPriority" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDeductionPriority" runat="server" ControlToValidate="rntbDeductionPriority"
                                            Display="Dynamic" ErrorMessage="Please enter Deduction Priority" ForeColor="Red"
                                            ValidationGroup="valDeductionCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDeductionPriority" runat="server" Text='<%# Eval("DEDUCTION_PRIORITY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="W2 Box"
                                    SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbW2TargetBox" runat="server" MaxLength="10" TabIndex="5"
                                            Text='<%# Bind("W2_TARGET_BOX") %>' Style="text-transform: uppercase" Width="80%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblW2Box" runat="server" Text='<%# Eval("W2_TARGET_BOX") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INVOLUNTARY_FLAG" FilterControlAltText="Filter INVOLUNTARY_FLAG column"
                                    HeaderText="Involuntary?" SortExpression="INVOLUNTARY_FLAG" UniqueName="INVOLUNTARY_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInvoluntaryFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INVOLUNTARY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInvoluntaryFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInvoluntary" runat="server">
                                            <script type="text/javascript">
                                                function rcbInvoluntaryFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("INVOLUNTARY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("INVOLUNTARY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInvoluntaryFlag" runat="server" Checked='<%# IIF(Eval("INVOLUNTARY_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbInvoluntaryFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInvoluntaryFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("INVOLUNTARY_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="USE_MAX_GARNISHMENT_FLAG" FilterControlAltText="Filter USE_MAX_GARNISHMENT_FLAG column"
                                    HeaderText="Use Max Garnish?" SortExpression="USE_MAX_GARNISHMENT_FLAG" UniqueName="USE_MAX_GARNISHMENT_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbMAXFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("USE_MAX_GARNISHMENT_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbMAXFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbMax" runat="server">
                                            <script type="text/javascript">
                                                function rcbMAXFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("USE_MAX_GARNISHMENT_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("USE_MAX_GARNISHMENT_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbUseMaxGarnishmentFlag" runat="server" Checked='<%# IIF(Eval("USE_MAX_GARNISHMENT_FLAG")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbUseMaxGarnishmentFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbUseMaxGarnishmentFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("USE_MAX_GARNISHMENT_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                                    HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployerContribFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployerContribFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployerContrib" runat="server">
                                            <script type="text/javascript">
                                                function rcbEmployerContribFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEmployerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmployerContribFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEmployerContribFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                                    HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployeeContribFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployeeContribFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployeeContrib" runat="server">
                                            <script type="text/javascript">
                                                function rcbEmployeeContribFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="9" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DRAFT_FLAG" FilterControlAltText="Filter DRAFT_FLAG column"
                                    HeaderText="Draft?" SortExpression="DRAFT_FLAG" UniqueName="DRAFT_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbdraftFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbdraftFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbdraft" runat="server">
                                            <script type="text/javascript">
                                                function rcbdraftFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                        <asp:CheckBox ID="cbDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                            TabIndex="10" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbDraftFlag" runat="server" TabIndex="10" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbDraftFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IN_OUT_DED_FLAG" FilterControlAltText="Filter IN_OUT_DED_FLAG column"
                                    HeaderText="In/Out?" SortExpression="IN_OUT_DED_FLAG" UniqueName="IN_OUT_DED_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("IN_OUT_DED_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbDED" runat="server">
                                            <script type="text/javascript">
                                                function rcbInFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("IN_OUT_DED_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("IN_OUT_DED_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInOutDedFlag" runat="server" Checked='<%# IIF(Eval("IN_OUT_DED_FLAG")="Y","True","False") %>'
                                            TabIndex="11" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbInOutDedFlag" runat="server" TabIndex="11" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInOutDedFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("IN_OUT_DED_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NONCASH_EARN_FLAG" FilterControlAltText="Filter NONCASH_EARN_FLAG column"
                                    HeaderText="NonCash Earning?" SortExpression="NONCASH_EARN_FLAG" UniqueName="NONCASH_EARN_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbNonCashFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NONCASH_EARN_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbNonCashFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbNonCashFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("NONCASH_EARN_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("NONCASH_EARN_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbNonCashEarnFlag" runat="server" Checked='<%# IIF(Eval("NONCASH_EARN_FLAG")="Y","True","False") %>'
                                            TabIndex="12" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbNonCashEarnFlag" runat="server" TabIndex="12" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbNonCashEarnFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("NONCASH_EARN_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="GL Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" DataValueField="PAY_INT_GL_ID"
                                            ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" DataTextField="GL_ACCOUNT"
                                            TabIndex="13" DropDownWidth="400px" EmptyMessage="Select" AppendDataBoundItems="true"
                                            DataSourceID="edsPayrollInterfaceGL" Height="200px" Width="80%">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrGLAccount" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 100px;">
                                                            <asp:Label ID="lblGLAccount" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="display: none;">
                                                            <asp:Label ID="lblIntId" runat="server" Text='<%# Eval("PAY_INT_GL_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandGLAccount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ControlToValidate="rcbGLAccount"
                                            Display="Dynamic" ErrorMessage="Please select GL Account" ForeColor="red" ValidationGroup="valDeductionCodes"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="True" />
                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column"
                                    HeaderText="GL Description" SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblInsGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteDeductionCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Deduction Code -{0}?"
                                    ConfirmTextFields="DEDUCTION_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsDeductionCodes" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="DEDUCTIONS" Include="PAYROLL_INTERFACE_GL" OrderBy="it.DEDUCTION_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="INVOLUNTARY_FLAG" DbType="String" />
                            <asp:Parameter Name="USE_MAX_GARNISHMENT_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                            <asp:Parameter Name="IN_OUT_DED_FLAG" DbType="String" />
                            <asp:Parameter Name="NONCASH_EARN_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="INVOLUNTARY_FLAG" DbType="String" />
                            <asp:Parameter Name="USE_MAX_GARNISHMENT_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                            <asp:Parameter Name="IN_OUT_DED_FLAG" DbType="String" />
                            <asp:Parameter Name="NONCASH_EARN_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayrollInterfaceGL" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
