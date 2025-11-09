<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TaxTypes.aspx.vb" Inherits="Admin_TaxTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmTaxTypes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="lpTaxTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramTaxTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTaxTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTaxTypes" LoadingPanelID="lpTaxTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbStateCodes" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgTaxTypes_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 183;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgTaxTypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgTaxTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        $find("<%= rgTaxTypes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgTaxTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgTaxTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgTaxTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgTaxTypes_OnGridCreated($find("<%= rgTaxTypes.ClientID%>"), ' ');
                }
                function rcbOffset_OnClientSelectedIndexChanged(sender, eventArgs) {

                    document.getElementById("<%= hfTaxTypID.ClientID %>").value = $telerik.findElement(eventArgs.get_item().get_element(), "lblITaxTypID").innerHTML;

                }

                function rcbGLAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfPayGLID.ClientID %>").value = $telerik.findElement(eventArgs.get_item().get_element(), "lblPayGLID").innerHTML;
                        $find(sender.get_id().replace("rcbGLAccount", "rtbPayDesc")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblDesc").innerHTML);
                    }
                }

                function rcbGLAccount_OnClientDropDownClosed(sender, eventArgs) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfPayGLID.ClientID %>").value = "";
                        $find(sender.get_id().replace("rcbGLAccount", "rtbPayDesc")).set_value("");
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblTaxTypes" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgTaxTypes" runat="server" DataSourceID="edsTaxTypeCodes" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" Width="100%" AllowSorting="true" AllowAutomaticDeletes="true"
                        AllowFilteringByColumn="false" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="4">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgTaxTypes_OnGridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="TaxTypeCodes" />
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsTaxTypeCodes" EditMode="InPlace"
                            AllowMultiColumnSorting="True" DataKeyNames="TAX_TYP_ID" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Tax Types" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Tax Types"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTaxType">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="SORT_ORDER" DataType="System.Int16" FilterControlAltText="Filter SORT_ORDER column"
                                    HeaderText="Sort Order" SortExpression="SORT_ORDER" UniqueName="SORT_ORDER" FilterControlWidth="70%"
                                    DefaultInsertValue="0" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSortOrder" runat="server" Text='<%# Bind("SORT_ORDER") %>'
                                            NumberFormat-GroupSeparator="" TabIndex="1" Width="80%" MaxLength="3" Style="text-align: right;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <NumberFormat DecimalDigits="0" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSortOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSortOrder" runat="server" ErrorMessage="Please enter Sort Order"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbSortOrder"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSortOrder" runat="server" Text='<%# Eval("SORT_ORDER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAX_AUTHORITY" FilterControlAltText="Filter TAX_AUTHORITY column"
                                    HeaderText="Tax Authority" SortExpression="TAX_AUTHORITY" UniqueName="TAX_AUTHORITY"
                                    FilterControlWidth="95%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbTaxAuthority" runat="server" Text='<%# Bind("TAX_AUTHORITY") %>'
                                            EmptyMessage="Select " TabIndex="2" Width="90%" MarkFirstMatch="true" Filter="StartsWith"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="FEDERAL" Value="FEDERAL" />
                                                <telerik:RadComboBoxItem runat="server" Text="STATE" Value="STATE" />
                                                <telerik:RadComboBoxItem runat="server" Text="LOCAL" Value="LOCAL" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvTaxAuthority" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTaxAuthority" runat="server" ErrorMessage="Please select Tax Authority"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbTaxAuthority"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbETaxAuthority" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAX_AUTHORITY").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbETaxAuthority_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="FEDERAL" Value="FEDERAL" />
                                                <telerik:RadComboBoxItem runat="server" Text="STATE" Value="STATE" />
                                                <telerik:RadComboBoxItem runat="server" Text="LOCAL" Value="LOCAL" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbETaxAuthority" runat="server">
                                            <script type="text/javascript">
                                                function rcbETaxAuthority_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("TAX_AUTHORITY", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("TAX_AUTHORITY", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTaxAuthority" runat="server" Text='<%# Eval("TAX_AUTHORITY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAX_TYP_CODE" FilterControlAltText="Filter TAX_TYP_CODE column"
                                    HeaderText="Tax Type" SortExpression="TAX_TYP_CODE" UniqueName="TAX_TYP_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbTaxTypeCode" runat="server" Text='<%# Bind("TAX_TYP_CODE") %>'
                                            Style="text-transform: uppercase;" Width="80%" TabIndex="3" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvTaxTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTaxTypeCode" runat="server" ErrorMessage="Please enter Tax Type"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbTaxTypeCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTaxTypCode" runat="server" Text='<%# Eval("TAX_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" TabIndex="4" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTaxDesc" runat="server" ErrorMessage="Please enter Description"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAX_DEDUCTION_ORDER" DataType="System.Int16"
                                    FilterControlAltText="Filter TAX_DEDUCTION_ORDER column" HeaderText="Tax Deduction Order"
                                    DefaultInsertValue="0" SortExpression="TAX_DEDUCTION_ORDER" UniqueName="TAX_DEDUCTION_ORDER"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rnxtTaxDedOrder" runat="server" Text='<%# Bind("TAX_DEDUCTION_ORDER") %>'
                                            NumberFormat-GroupSeparator="" TabIndex="5" Width="80%" MaxLength="3" Style="text-align: right;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <NumberFormat DecimalDigits="0" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvTaxDedOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTaxDedOrder" runat="server" ErrorMessage="Please enter Tax Deduction Order"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rnxtTaxDedOrder"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTaxDedOrder" runat="server" Text='<%# Eval("TAX_DEDUCTION_ORDER") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_OVERRIDE_FLAG" FilterControlAltText="Filter ALLOW_OVERRIDE_FLAG column"
                                    HeaderText="Allow Override?" SortExpression="ALLOW_OVERRIDE_FLAG" UniqueName="ALLOW_OVERRIDE_FLAG"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" AllowFiltering="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAllowOverRideFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_OVERRIDE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbAllowOverRideFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAllowOverRideFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbAllowOverRideFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ALLOW_OVERRIDE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ALLOW_OVERRIDE_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkAllowOverrideFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkAllowOverrideFlag" runat="server" Checked='<%# IIF(Eval("ALLOW_OVERRIDE_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkAllowOverrideFlag" runat="server" Checked='<%# IIF(Eval("ALLOW_OVERRIDE_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                                    HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" AllowFiltering="True">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployerContribFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployerContribFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployerContribFlag" runat="server">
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
                                        <asp:CheckBox ID="chkEmployerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkEmployerContribFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkEmployerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                                    HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                                    AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployeeContribFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployeeContribFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployeeContribFlag" runat="server">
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
                                        <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAX_TYPE_CODES2.TAX_TYP_CODE" FilterControlAltText="Filter TAX_TYPE_CODES2.TAX_TYP_CODE column"
                                    HeaderText="Offset" SortExpression="TAX_TYPE_CODES2.TAX_TYP_CODE" UniqueName="TAX_TYPE_CODES2.TAX_TYP_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbOffset" runat="server" DataTextField="TAX_TYP_CODE" OnClientSelectedIndexChanged="rcbOffset_OnClientSelectedIndexChanged"
                                            TabIndex="9" DataValueField="TAX_TYP_ID" DataSourceID="edsCbTax" DropDownWidth="550px"
                                            EnableLoadOnDemand="true" SelectedValue='<%# Bind("OFFSET_TAX_TYP_ID") %>' Filter="StartsWith"
                                            Width="90%" MarkFirstMatch="true" HighlightTemplatedItems="true" EmptyMessage="Select"
                                            Height="200px" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblhdrAuthCode" runat="server" Text="Tax Type"></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblhdrTaxAuth" runat="server" Text="Tax Authority"></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblhdrTaxDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            <asp:Label ID="lblAuthCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_TYP_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;">
                                                            <asp:Label ID="lblTaxAuth" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_AUTHORITY") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;">
                                                            <asp:Label ID="lblTaxDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblITaxTypID" runat="server" Text='<%# Eval("TAX_TYP_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbOffset" runat="server" DataTextField="TAX_TYP_CODE" OnClientSelectedIndexChanged="rcbOffset_OnClientSelectedIndexChanged"
                                            TabIndex="9" DataValueField="TAX_TYP_ID" DataSourceID="edsCbTax" DropDownWidth="450px"
                                            Filter="StartsWith" Width="90%" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            EmptyMessage="Select" Enabled="false" Height="200px" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblhdrAuthCode" runat="server" Text="Tax Type"></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblhdrTaxAuth" runat="server" Text="Tax Authority"></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblhdrTaxDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblhdrTaxTypID" runat="server" Text="TAX_TYP_ID"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblAuthCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_TYP_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblTaxAuth" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_AUTHORITY") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblTaxDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblTaxTypID" runat="server" Text='<%# Eval("TAX_TYP_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCbTaxTypCode" runat="server" Text='<%# Eval("TAX_TYPE_CODES2.TAX_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="GL Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" DataTextField="GL_ACCOUNT"
                                            OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChanged" TabIndex="10"
                                            OnClientDropDownClosed="rcbGLAccount_OnClientDropDownClosed" EnableLoadOnDemand="true"
                                            SelectedValue='<%# Bind("PAY_INT_GL_ID") %>' DataValueField="PAY_INT_GL_ID" DataSourceID="edsPayIntGL"
                                            DropDownWidth="300px" Width="90%" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            EmptyMessage="Select" Height="200px" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblhdrAuthCode" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:Label ID="lblAuthCode" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 150px;">
                                                            <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblPayGLID" runat="server" Text='<%# Eval("PAY_INT_GL_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvGLAccount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ErrorMessage="Please enter Gl Account"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbGLAccount"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayDesc" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column"
                                    HeaderText="Description" SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION" UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayDesc" ReadOnly="true" runat="server" Width="80%" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPayDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPayDesc" runat="server" ErrorMessage="Please enter Description"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbPayDesc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayDesc" ReadOnly="true" runat="server" Width="80%" TabIndex="11"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPayDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPayDesc" runat="server" ErrorMessage="Please enter Description"
                                            ValidationGroup="TaxTypeCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbPayDesc"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                    <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="400px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteTaxType" ConfirmTextFormatString="Are you sure you want to delete the Tax Type : {0} ?"
                                    ConfirmTextFields="TAX_TYP_CODE">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsTaxTypeCodes" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
                        EnableInsert="true" EnableDelete="true" EnableUpdate="true" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="TAX_TYPE_CODES" Include="PAYROLL_INTERFACE_GL,TAX_TYPE_CODES2"
                        OrderBy="it.SORT_ORDER">
                        <InsertParameters>
                            <asp:Parameter Name="TAX_TYP_ID" DbType="Int32" />
                            <asp:Parameter Name="ALLOW_OVERRIDE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ALLOW_OVERRIDE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayIntGL" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
                        DefaultContainerName="AdminPayrollCycleEntities" EnableFlattening="False" EntitySetName="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsCbTax" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
                        DefaultContainerName="AdminPayrollCycleEntities" EnableFlattening="False" EntitySetName="TAX_TYPE_CODES"
                        OrderBy="it.SORT_ORDER" Where="it.tax_typ_id <> @P_TAXID">
                        <WhereParameters>
                            <asp:ControlParameter Name="P_TAXID" ControlID="hfTaxTypID" PropertyName="Value"
                                DbType="Int32" />
                        </WhereParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfPayGLID" runat="server" />
                    <asp:HiddenField ID="hfTaxTypID" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
