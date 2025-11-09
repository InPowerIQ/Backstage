<%@ Page Language="VB" AutoEventWireup="false" CodeFile="StateCodes.aspx.vb" Inherits="Admin_StateCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmStateCodes" runat="server">
    <telerik:RadScriptManager ID="rsmStateCodes" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="lpStateCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramStateCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblStateCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblStateCodes" LoadingPanelID="lpStateCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbStateCodes" runat="server">
            <script language="javascript" type="text/javascript">
                var browserWinHeight;
                var AllowRowSelect = "Y";
                var SelectedIndex;
                var otherCtrlHt = 200;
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
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });


                    rgStateCodes_OnGridCreated();
                    rgParameters_OnGridCreated();
                    rgAllowableValues_OnGridCreated();
                }

                function rgStateCodes_OnGridCreated(sender, args) {
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var rgStateCodes = $find("<%= rgStateCodes.ClientID %>").GridDataDiv;
                    var dhStateCodes = $find("<%= rgStateCodes.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var StateCodesDecidedHt = usableHt * 0.25;

                    if (StateCodesDecidedHt > dhStateCodes) {
                        rgStateCodes.style.height = dhStateCodes + "px";
                        $find("<%= rgStateCodes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgStateCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        rgStateCodes.style.height = StateCodesDecidedHt + "px";
                        $find("<%= rgStateCodes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgStateCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgStateCodes").get_masterTableView().get_selectedItems().length > 0) {
                        rgStateCodes.scrollTop = $find("rgStateCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgParameters_OnGridCreated(sender, args) {
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = $find("<%= rgParameters.ClientID %>").GridDataDiv;
                    var provdecidedHt = usableHt * 0.2;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgParameters.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgParameters.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgParameters.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgParameters.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgParameters.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAllowableValues_OnGridCreated(sender, args) {
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var rgAllowableValues = $find("<%= rgAllowableValues.ClientID %>").GridDataDiv;
                    var dhAllowableValues = $find("<%= rgAllowableValues.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var AllowableValuesDecidedHt = usableHt * 0.15;

                    if (AllowableValuesDecidedHt > dhAllowableValues) {
                        rgAllowableValues.style.height = dhAllowableValues + "px";
                        $find("<%= rgAllowableValues.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAllowableValues.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        rgAllowableValues.style.height = AllowableValuesDecidedHt + "px";
                        $find("<%= rgAllowableValues.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAllowableValues.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgAllowableValues").get_masterTableView().get_selectedItems().length > 0) {
                        rgAllowableValues.scrollTop = $find("rgAllowableValues").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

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
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                }

                function ParameterAddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    else if ($find('<%= rgStateCodes.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select State Codes before adding Parameter");
                        return false;
                    }
                }

                function AllowedAddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    else if ($find('<%= rgParameters.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Parameter before adding Allowed Value");
                        return false;
                    }
                }

                function rgAllowableValues_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("AllowedValues")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rgParameters_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("Parameters")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rgStateCodes_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("StateCodes")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }

                }

                function StateCodes_OnClientKeyPressing(sender, args) {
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

                function showHideClearFilter_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblStateCodes" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgStateCodes" runat="server" DataSourceID="edsPayrollStates"
                        GroupPanelPosition="Top" Width="100%" AllowSorting="true" AllowAutomaticDeletes="true"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="4">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgStateCodes_OnGridCreated" OnRowSelecting="radgrid_OnRowSelecting"
                                OnCommand="rgStateCodes_OnCommand" OnRowClick="radgrid_OnRowClick" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="StateCodes" />
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsPayrollStates" DataKeyNames="PAYROLL_STATE_ID"
                            AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add State Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return AddNewButton_OnClientClick(this);" ToolTip="Add State Code"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddProviderTitle" runat="server" Text="Add State Code" CommandName="InitInsert"
                                                OnClientClick="return AddNewButton_OnClientClick(this);" ToolTip="Add State Code"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                CommandName="ClearFilter" OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                CommandName="ShowFilter" OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditStateCodes">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="STATE_CODE" FilterControlAltText="Filter STATE_CODE column"
                                    HeaderText="Code" SortExpression="STATE_CODE" UniqueName="STATE_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbStateCode" runat="server" Text='<%# Bind("STATE_CODE") %>'
                                            Style="text-transform: uppercase;" Width="80%" MaxLength="2" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ErrorMessage="Please enter Code"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbStateCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStateCode" runat="server" Text='<%# Eval("STATE_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE_NUMBER" FilterControlAltText="Filter STATE_NUMBER column"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true" HeaderText="Num" SortExpression="STATE_NUMBER"
                                    UniqueName="STATE_NUMBER">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbStateNum" runat="server" Text='<%# Bind("STATE_NUMBER") %>'
                                            TabIndex="2" Width="80%" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvNum" runat="server" ErrorMessage="Please enter State Number"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbStateNum"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStateNum" runat="server" Text='<%# Eval("STATE_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="75px" />
                                    <ItemStyle HorizontalAlign="Left" Width="75px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE_NAME" FilterControlAltText="Filter STATE_NAME column"
                                    HeaderText="State Name" SortExpression="STATE_NAME" UniqueName="STATE_NAME" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbStateName" runat="server" Text='<%# Bind("STATE_NAME") %>'
                                            MaxLength="40" TabIndex="3" Style="text-transform: uppercase;" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvStateName" runat="server" ErrorMessage="Please enter State Name"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbStateName"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStateName" runat="server" Text='<%# Eval("STATE_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="320px" />
                                    <ItemStyle HorizontalAlign="Left" Width="320px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INCOME_TAX_FLAG" FilterControlAltText="Filter INCOME_TAX_FLAG column"
                                    HeaderText="State?" SortExpression="INCOME_TAX_FLAG" UniqueName="INCOME_TAX_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbIncomeTaxFlag" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCOME_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbIncomeTaxFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbIncomeTaxFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbIncomeTaxFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("INCOME_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("INCOME_TAX_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkIncTaxFlag" runat="server" Checked='<%# IIF(Eval("INCOME_TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkIncTaxFlag" runat="server" Checked='<%# IIF(Eval("INCOME_TAX_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkIncTaxFlag" runat="server" TabIndex="4" Checked="true" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="UNEMPLOYMENT_TAX_FLAG" FilterControlAltText="Filter UNEMPLOYMENT_TAX_FLAG column"
                                    HeaderText="Unemploy?" SortExpression="UNEMPLOYMENT_TAX_FLAG" UniqueName="UNEMPLOYMENT_TAX_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbUnemploy" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("UNEMPLOYMENT_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbUnemploy_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbUnemploy" runat="server">
                                            <script type="text/javascript">
                                                function rcbUnemploy_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("UNEMPLOYMENT_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("UNEMPLOYMENT_TAX_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkUnempTaxFlag" runat="server" Checked='<%# IIF(Eval("UNEMPLOYMENT_TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkUnempTaxFlag" runat="server" TabIndex="5" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkUnempTaxFlag" runat="server" Checked='<%# IIF(Eval("UNEMPLOYMENT_TAX_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISABILITY_TAX_FLAG" FilterControlAltText="Filter DISABILITY_TAX_FLAG column"
                                    HeaderText="Disability?" SortExpression="DISABILITY_TAX_FLAG" UniqueName="DISABILITY_TAX_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDisability" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISABILITY_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbDisability_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbDisability" runat="server">
                                            <script type="text/javascript">
                                                function rcbDisability_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISABILITY_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISABILITY_TAX_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkDisablTaxFlag" runat="server" Checked='<%# IIF(Eval("DISABILITY_TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkDisablTaxFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkDisablTaxFlag" runat="server" Checked='<%# IIF(Eval("DISABILITY_TAX_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WORKERS_COMP_TAX" FilterControlAltText="Filter WORKERS_COMP_TAX column"
                                    HeaderText="Work Comp?" SortExpression="WORKERS_COMP_TAX" UniqueName="WORKERS_COMP_TAX">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWorkComp" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("WORKERS_COMP_TAX").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbWorkComp_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbWorkComp" runat="server">
                                            <script type="text/javascript">
                                                function rcbWorkComp_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("WORKERS_COMP_TAX", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("WORKERS_COMP_TAX", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkWorkCompTaxFlag" runat="server" Checked='<%# IIF(Eval("WORKERS_COMP_TAX")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkWorkCompTaxFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkWorkCompTaxFlag" runat="server" Checked='<%# IIF(Eval("WORKERS_COMP_TAX")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MUNICIPAL_TAX_FLAG" FilterControlAltText="Filter MUNICIPAL_TAX_FLAG column"
                                    HeaderText="Municipal?" SortExpression="MUNICIPAL_TAX_FLAG" UniqueName="MUNICIPAL_TAX_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbMunicipal" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("MUNICIPAL_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbMunicipal_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbMunicipal" runat="server">
                                            <script type="text/javascript">
                                                function rcbMunicipal_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("MUNICIPAL_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("MUNICIPAL_TAX_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkMunicipTaxFlag" runat="server" Checked='<%# IIF(Eval("MUNICIPAL_TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkMunicipTaxFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkMunicipTaxFlag" runat="server" Checked='<%# IIF(Eval("MUNICIPAL_TAX_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SCHOOL_TAX_FLAG" FilterControlAltText="Filter SCHOOL_TAX_FLAG column"
                                    HeaderText="School?" SortExpression="SCHOOL_TAX_FLAG" UniqueName="SCHOOL_TAX_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSchool" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SCHOOL_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSchool_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSchool" runat="server">
                                            <script type="text/javascript">
                                                function rcbSchool_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SCHOOL_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SCHOOL_TAX_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkSchoolTaxFlag" runat="server" Checked='<%# IIF(Eval("SCHOOL_TAX_FLAG")="Y","True","False") %>'
                                            TabIndex="9" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkSchoolTaxFlag" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSchoolTaxFlag" runat="server" Checked='<%# IIF(Eval("SCHOOL_TAX_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_125_SIT" FilterControlAltText="Filter PRE_TAX_125_SIT column"
                                    HeaderText="125 SIT?" SortExpression="PRE_TAX_125_SIT" UniqueName="PRE_TAX_125_SIT">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcb125SIT" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_125_SIT").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcb125SIT_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsb125SIT" runat="server">
                                            <script type="text/javascript">
                                                function rcb125SIT_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_125_SIT", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_125_SIT", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chk125SitTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SIT")="Y","True","False") %>'
                                            TabIndex="10" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chk125SitTaxFlag" runat="server" TabIndex="10" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chk125SitTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SIT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_125_SUI" FilterControlAltText="Filter PRE_TAX_125_SUI column"
                                    HeaderText="125 SUI?" SortExpression="PRE_TAX_125_SUI" UniqueName="PRE_TAX_125_SUI">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcb125SUI" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_125_SUI").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcb125SUI_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsb125SUI" runat="server">
                                            <script type="text/javascript">
                                                function rcb125SUI_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_125_SUI", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_125_SUI", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chk125SuiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SUI")="Y","True","False") %>'
                                            TabIndex="11" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chk125SuiTaxFlag" runat="server" TabIndex="11" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chk125SuiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SUI")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_125_SDI" FilterControlAltText="Filter PRE_TAX_125_SDI column"
                                    HeaderText="125 SDI?" SortExpression="PRE_TAX_125_SDI" UniqueName="PRE_TAX_125_SDI">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcb125SDI" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_125_SDI").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcb125SDI_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsb125SDI" runat="server">
                                            <script type="text/javascript">
                                                function rcb125SDI_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_125_SDI", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_125_SDI", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chk125SdiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SDI")="Y","True","False") %>'
                                            TabIndex="12" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chk125SdiTaxFlag" runat="server" TabIndex="12" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chk125SdiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_SDI")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_125_LOCAL" FilterControlAltText="Filter PRE_TAX_125_LOCAL column"
                                    HeaderText="125 Local?" SortExpression="PRE_TAX_125_LOCAL" UniqueName="PRE_TAX_125_LOCAL">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcb125Local" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_125_LOCAL").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcb125Local_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsb125Local" runat="server">
                                            <script type="text/javascript">
                                                function rcb125Local_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_125_LOCAL", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_125_LOCAL", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chk125LocalTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_LOCAL")="Y","True","False") %>'
                                            TabIndex="13" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chk125LocalTaxFlag" runat="server" TabIndex="13" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chk125LocalTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_125_LOCAL")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_SAV_SIT" FilterControlAltText="Filter PRE_TAX_SAV_SIT column"
                                    HeaderText="Sav SIT?" SortExpression="PRE_TAX_SAV_SIT" UniqueName="PRE_TAX_SAV_SIT">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSavSIT" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_SAV_SIT").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSavSIT_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSavSIT" runat="server">
                                            <script type="text/javascript">
                                                function rcbSavSIT_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_SAV_SIT", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_SAV_SIT", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkSavSitTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SIT")="Y","True","False") %>'
                                            TabIndex="14" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkSavSitTaxFlag" runat="server" TabIndex="14" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSavSitTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SIT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_SAV_SUI" FilterControlAltText="Filter PRE_TAX_SAV_SUI column"
                                    HeaderText="Sav SUI?" SortExpression="PRE_TAX_SAV_SUI" UniqueName="PRE_TAX_SAV_SUI">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSavSUI" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_SAV_SUI").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSavSUI_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSavSUI" runat="server">
                                            <script type="text/javascript">
                                                function rcbSavSUI_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_SAV_SUI", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_SAV_SUI", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkSavSuiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SUI")="Y","True","False") %>'
                                            TabIndex="15" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkSavSuiTaxFlag" runat="server" TabIndex="15" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSavSuiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SUI")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_SAV_SDI" FilterControlAltText="Filter PRE_TAX_SAV_SDI column"
                                    HeaderText="Sav SDI?" SortExpression="PRE_TAX_SAV_SDI" UniqueName="PRE_TAX_SAV_SDI">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSavSDI" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_SAV_SDI").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSavSDI_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSavSDI" runat="server">
                                            <script type="text/javascript">
                                                function rcbSavSDI_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_SAV_SDI", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_SAV_SDI", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkSavSdiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SDI")="Y","True","False") %>'
                                            TabIndex="16" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkSavSdiTaxFlag" runat="server" TabIndex="16" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSavSdiTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_SDI")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_TAX_SAV_LOCAL" FilterControlAltText="Filter PRE_TAX_SAV_LOCAL column"
                                    HeaderText="Sav Local?" SortExpression="PRE_TAX_SAV_LOCAL" UniqueName="PRE_TAX_SAV_LOCAL">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSavLocal" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRE_TAX_SAV_LOCAL").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSavLocal_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSavLocal" runat="server">
                                            <script type="text/javascript">
                                                function rcbSavLocal_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRE_TAX_SAV_LOCAL", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRE_TAX_SAV_LOCAL", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkSavLocalTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_LOCAL")="Y","True","False") %>'
                                            TabIndex="17" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkSavLocalTaxFlag" runat="server" TabIndex="17" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSavLocalTaxFlag" runat="server" Checked='<%# IIF(Eval("PRE_TAX_SAV_LOCAL")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                  <telerik:GridTemplateColumn DataField="ACA_REP_REQ_FLAG" FilterControlAltText="Filter ACA_REP_REQ_FLAG column"
                                    HeaderText="ACA Reporting?" SortExpression="ACA_REP_REQ_FLAG" UniqueName="ACA_REP_REQ_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAcaRep" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ACA_REP_REQ_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbAcaRep_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAcaRep" runat="server">
                                            <script type="text/javascript">
                                                function rcbAcaRep_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ACA_REP_REQ_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ACA_REP_REQ_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkAcaRepFlag" runat="server" Checked='<%# IIf(Eval("ACA_REP_REQ_FLAG") = "Y", "True", "False") %>'
                                            TabIndex="18" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkAcaRepFlag" runat="server" TabIndex="18" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkAcaRepFlag" runat="server" Checked='<%# IIf(Eval("ACA_REP_REQ_FLAG") = "Y", "True", "False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                 <telerik:GridTemplateColumn DataField="SUTA_TAX_LIMIT" FilterControlAltText="Filter SUTA_TAX_LIMIT column"
                                    DataType="System.Decimal" HeaderText="Suta Tax Limit" SortExpression="SUTA_TAX_LIMIT"
                                    UniqueName="SUTA_TAX_LIMIT" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSuta" runat="server" Text='<%# Bind("SUTA_TAX_LIMIT") %>'
                                            Width="90%" Style="text-align: right;" Type="Number" MaxLength="9" NumberFormat-DecimalDigits="2"
                                            TabIndex="18" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSuta" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSuta" runat="server" ErrorMessage="Please enter Suta Tax Limit"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbSuta"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSuta" runat="server" Text='<%#string.Format("{0:n2}", Eval("SUTA_TAX_LIMIT")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SUPP_CALC_METHOD" FilterControlAltText="Filter SUPP_CALC_METHOD column"
                                    HeaderText="Supp Calc Method" SortExpression="SUPP_CALC_METHOD" UniqueName="SUPP_CALC_METHOD"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSuppCalcMethod" runat="server" Text='<%# Bind("SUPP_CALC_METHOD") %>'
                                            EmptyMessage="Select " TabIndex="19" Width="90%" OnClientKeyPressing="StateCodes_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="CURRENTAGGREGATION" Value="CURRENTAGGREGATION" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLAT" Value="FLAT" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREVIOUSAGGREGATION" Value="PREVIOUSAGGREGATION" />
                                                <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvSupp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSupp" runat="server" ErrorMessage="Please select Supp Calc Method"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbSuppCalcMethod"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbSuppCalcMethod" runat="server" Text='<%# Bind("SUPP_CALC_METHOD") %>'
                                            TabIndex="19" Width="90%" OnClientKeyPressing="StateCodes_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="CURRENTAGGREGATION" Value="CURRENTAGGREGATION" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLAT" Value="FLAT" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREVIOUSAGGREGATION" Value="PREVIOUSAGGREGATION" />
                                                <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvSupp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSupp" runat="server" ErrorMessage="Please select Supp Calc Method"
                                            ValidationGroup="StateCodes" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbSuppCalcMethod"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSuppCalc" runat="server" Text='<%# Eval("SUPP_CALC_METHOD") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteStateCodes" ConfirmTextFormatString="Are you sure you want to delete the State Code - {0} ?"
                                    ConfirmTextFields="STATE_CODE">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle Width="60px" Wrap="False" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPayrollStates" runat="server" ConnectionString="name=AdminPayrollEntities"
                        DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="PAYROLL_STATES"
                        EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.STATE_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="PRE_TAX_SAV_LOCAL" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SDI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SUI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SIT" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_LOCAL" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SDI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SUI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SIT" DbType="String" />
                            <asp:Parameter Name="SCHOOL_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="MUNICIPAL_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="WORKERS_COMP_TAX" DbType="String" />
                            <asp:Parameter Name="DISABILITY_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="UNEMPLOYMENT_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="INCOME_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="ACA_REP_REQ_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="PRE_TAX_SAV_LOCAL" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SDI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SUI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_SAV_SIT" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_LOCAL" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SDI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SUI" DbType="String" />
                            <asp:Parameter Name="PRE_TAX_125_SIT" DbType="String" />
                            <asp:Parameter Name="SCHOOL_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="MUNICIPAL_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="WORKERS_COMP_TAX" DbType="String" />
                            <asp:Parameter Name="DISABILITY_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="UNEMPLOYMENT_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="INCOME_TAX_FLAG" DbType="String" />
                            <asp:Parameter Name="ACA_REP_REQ_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblParam" runat="server" Text="Parameters" Font-Bold="True"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgParameters" runat="server" DataSourceID="edsParameters" AllowSorting="true"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                        GridLines="None" Width="100%" GroupPanelPosition="Top">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" ScrollHeight="100px">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgParameters_OnGridCreated" OnRowSelecting="radgrid_OnRowSelecting"
                                OnCommand="rgParameters_OnCommand" OnRowClick="radgrid_OnRowClick" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="Parameters" />
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsParameters" DataKeyNames="STATE_PARAM_ID"
                            AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Parameter" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return ParameterAddNewButton_OnClientClick(this);" ToolTip="Add Parameter"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddProviderTitle" runat="server" Text="Add Parameter" CommandName="InitInsert"
                                                OnClientClick="return ParameterAddNewButton_OnClientClick(this);" ToolTip="Add Parameter"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                CommandName="ClearFilter" OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                CommandName="ShowFilter" OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditParameter">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="TAX_AUTHORITIES.TAX_AUTH_CODE" FilterControlWidth="70%"
                                    FilterControlAltText="TAX_AUTHORITIES.TAX_AUTH_CODE column" HeaderText="Tax Authority"
                                    AutoPostBackOnFilter="true" SortExpression="TAX_AUTHORITIES.TAX_AUTH_CODE" UniqueName="TAX_AUTHORITIES.TAX_AUTH_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbTaxAuthCode" runat="server" DataTextField="TAX_AUTH_CODE"
                                            EnableLoadOnDemand="true" TabIndex="1" SelectedValue='<%# Bind("TAX_AUTH_ID") %>'
                                            DataValueField="TAX_AUTH_ID" DataSourceID="edsTaxAuthEntparam" DropDownWidth="400px"
                                            Width="80%" MarkFirstMatch="true" HighlightTemplatedItems="true" EmptyMessage="Select"
                                            Height="200px" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="StateCodes_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblhdrAuthCode" runat="server" Text="Authority"></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" align="left" valign="top">
                                                            <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblAuthCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_AUTH_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblTaxAuthID" runat="server" Text='<%# Eval("TAX_AUTH_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvTaxAuthCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTaxAuthCode" runat="server" ErrorMessage="Please select Tax Authority"
                                            ValidationGroup="Parameters" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbTaxAuthCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTaxAuth" runat="server" Text='<%# Eval("TAX_AUTHORITIES.TAX_AUTH_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_ORDER column"
                                    HeaderText="Disp Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDispOrder" runat="server" Text='<%# Bind("DISPLAY_ORDER") %>'
                                            EnabledStyle-HorizontalAlign="Right" TabIndex="2" Width="80%" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            NumberFormat-DecimalDigits="0">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvDispOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDispOrder" runat="server" ErrorMessage="Please enter Display Order"
                                            ValidationGroup="Parameters" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbDispOrder"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDispOrder" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PARAM_NAME" FilterControlAltText="Filter PARAM_NAME column"
                                    HeaderText="Param Name" SortExpression="PARAM_NAME" UniqueName="PARAM_NAME" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbParamName" runat="server" Text='<%# Bind("PARAM_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="60" TabIndex="3" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvParamName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvParamName" runat="server" ErrorMessage="Please enter Param Name"
                                            ValidationGroup="Parameters" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbParamName"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblParamNames" runat="server" Text='<%# Eval("PARAM_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="60" TabIndex="4" Style="text-transform: uppercase;" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                            ValidationGroup="Parameters" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_IN_CHECKSTUB" FilterControlAltText="Filter SHOW_IN_CHECKSTUB column"
                                    HeaderText="Show in Checkstub?" SortExpression="SHOW_IN_CHECKSTUB" UniqueName="SHOW_IN_CHECKSTUB">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCheckstub" Width="70%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_IN_CHECKSTUB").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCheckstub_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCheckstub" runat="server">
                                            <script type="text/javascript">
                                                function rcbCheckstub_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SHOW_IN_CHECKSTUB", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SHOW_IN_CHECKSTUB", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkShwInChkStubFlag" runat="server" Checked='<%# IIF(Eval("SHOW_IN_CHECKSTUB")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkShwInChkStubFlag" runat="server" TabIndex="5" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkShwInChkStubFlag" runat="server" Checked='<%# IIF(Eval("SHOW_IN_CHECKSTUB")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_VALUE_EDIT" FilterControlAltText="Filter ALLOW_VALUE_EDIT column"
                                    HeaderText="Allow Edit?" SortExpression="ALLOW_VALUE_EDIT" UniqueName="ALLOW_VALUE_EDIT">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAllowEdit" Width="70%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOW_VALUE_EDIT").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbAllowEdit_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAllowEdit" runat="server">
                                            <script type="text/javascript">
                                                function rcbAllowEdit_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ALLOW_VALUE_EDIT", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ALLOW_VALUE_EDIT", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkAlwValEditFlag" runat="server" Checked='<%# IIF(Eval("ALLOW_VALUE_EDIT")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkAlwValEditFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkAlwValEditFlag" runat="server" Checked='<%# IIF(Eval("ALLOW_VALUE_EDIT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VALUE_DATA_TYPE" FilterControlAltText="Filter VALUE_DATA_TYPE column"
                                    HeaderText="Edit Data Type" SortExpression="VALUE_DATA_TYPE" UniqueName="VALUE_DATA_TYPE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbValData" runat="server" Text='<%# Bind("VALUE_DATA_TYPE") %>'
                                            TabIndex="7" Width="90%" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" OnClientKeyPressing="StateCodes_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="CHARACTER" Value="CHARACTER" />
                                                <telerik:RadComboBoxItem runat="server" Text="NUMBER" Value="NUMBER" />
                                                <telerik:RadComboBoxItem runat="server" Text="DATE" Value="DATE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvDataType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDataType" runat="server" ErrorMessage="Please enter Data Type"
                                            ValidationGroup="Parameters" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbValData"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblValDataTyp" runat="server" Text='<%# Eval("VALUE_DATA_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteParams" ConfirmTextFormatString="Are you sure you want to delete the Tax Authority - {0} ?"
                                    ConfirmTextFields="TAX_AUTHORITIES.TAX_AUTH_CODE">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle Width="50px" Wrap="False" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsParameters" runat="server" ConnectionString="name=AdminPayrollEntities"
                        DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="STATE_LOCAL_PARAMETERS"
                        Include="TAX_AUTHORITIES" EnableInsert="true" EnableDelete="true" OrderBy="it.DISPLAY_ORDER"
                        EnableUpdate="true">
                        <InsertParameters>
                            <asp:Parameter Name="SHOW_IN_CHECKSTUB" DbType="String" />
                            <asp:Parameter Name="ALLOW_VALUE_EDIT" DbType="String" />
                            <asp:ControlParameter ControlID="rgStateCodes" Name="PAYROLL_STATE_ID" DbType="Int32"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="SHOW_IN_CHECKSTUB" DbType="String" />
                            <asp:Parameter Name="ALLOW_VALUE_EDIT" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsTaxAuthEntparam" runat="server" ConnectionString="name=AdminPayrollEntities"
                        DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="TAX_AUTHORITIES"
                        OrderBy="it.TAX_AUTH_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblAllowedvalues" runat="server" Text="Allowed Values" Font-Bold="True"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAllowableValues" runat="server" DataSourceID="edsStateparamValues"
                                    AllowSorting="true" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                    Width="60%" AllowAutomaticUpdates="true" GroupPanelPosition="Top">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="True" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" SaveScrollPosition="true" />
                                        <ClientEvents OnGridCreated="rgAllowableValues_OnGridCreated" OnRowSelecting="radgrid_OnRowSelecting"
                                            OnCommand="rgAllowableValues_OnCommand" OnRowClick="radgrid_OnRowClick" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="AllowedValues" />
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="edsStateparamValues" DataKeyNames="STATE_PARAM_VALUE_ID"
                                        AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="Add Allowed Value" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Allowed Values" CommandName="InitInsert" OnClientClick="return AllowedAddNewButton_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkAddProviderTitle" runat="server" Text="Add Allowed Value"
                                                            CommandName="InitInsert" ToolTip="Add Allowed Value" SkinID="NoBold" OnClientClick="return AllowedAddNewButton_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return showHideClearFilter_OnClientClick(this)" Width="18px" Height="18px"
                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAllowdValues">
                                                <HeaderStyle Width="70px" />
                                                <ItemStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="STATE_PARAM_VALUE" FilterControlAltText="Filter STATE_PARAM_VALUE column"
                                                HeaderText="State Param Value" SortExpression="STATE_PARAM_VALUE" UniqueName="STATE_PARAM_VALUE"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbStParamVal" runat="server" Text='<%# Bind("STATE_PARAM_VALUE") %>'
                                                        MaxLength="60" TabIndex="1" Width="80%" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvDataType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDataType" runat="server" ErrorMessage="Please enter State Param Value"
                                                        ValidationGroup="AllowedValues" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbStParamVal"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblStParamVal" runat="server" Text='<%# Eval("STATE_PARAM_VALUE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="25%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        MaxLength="60" Style="text-transform: uppercase;" TabIndex="2" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                                        ValidationGroup="AllowedValues" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DEFAULT_VALUE_FLAG" FilterControlAltText="Filter DEFAULT_VALUE_FLAG column"
                                                HeaderText="Default?" SortExpression="DEFAULT_VALUE_FLAG" UniqueName="DEFAULT_VALUE_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDefault" Width="100%" runat="server" MarkFirstMatch="true"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEFAULT_VALUE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDefault_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDefault" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDefault_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DEFAULT_VALUE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DEFAULT_VALUE_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="chkDefValFlag" runat="server" Checked='<%# IIF(Eval("DEFAULT_VALUE_FLAG")="Y","True","False") %>'
                                                        TabIndex="3" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="chkDefValFlag" runat="server" TabIndex="3" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="chkDefValFlag" runat="server" Checked='<%# IIF(Eval("DEFAULT_VALUE_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                UniqueName="DeleteAllowedValues" ConfirmTextFormatString="Are you sure you want to delete the State Param Value - {0} ?"
                                                ConfirmTextFields="STATE_PARAM_VALUE">
                                                <HeaderStyle Width="8%" />
                                                <ItemStyle Width="8%" Wrap="False" HorizontalAlign="Center" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsStateparamValues" runat="server" ConnectionString="name=AdminPayrollEntities"
                                    DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="STATE_PARAM_VALUES"
                                    EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.STATE_PARAM_VALUE">
                                    <InsertParameters>
                                        <asp:Parameter Name="DEFAULT_VALUE_FLAG" DbType="String" />
                                        <asp:ControlParameter ControlID="rgParameters" Name="STATE_PARAM_ID" DbType="Int32"
                                            PropertyName="SelectedValue" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="DEFAULT_VALUE_FLAG" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                                <asp:HiddenField ID="hfSaveChanges" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
