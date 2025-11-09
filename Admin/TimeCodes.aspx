<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TimeCodes.aspx.vb" Inherits="Admin_TimeCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTimeCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmTimeCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpTimeCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramTimeCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTimeCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTimeCodes" LoadingPanelID="ralpTimeCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbTimeCodes" runat="server">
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
                    if ($find("rgTimeCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgTimeCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgTimeCodes_OnGridCreated($find("<%= rgTimeCodes.ClientID%>"), ' ');
                }

                function rcbGLAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        var lblGLDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblDescription").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbGLAccount", "lblGLDescription")).innerHTML = lblGLDescription;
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
        <table id="tblTimeCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgTimeCodes" runat="server" DataSourceID="edsTimeCodes" GroupPanelPosition="Top"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valTimeCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgTimeCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_TIME_CODE_ID" DataSourceID="edsTimeCodes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Time Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Time Code" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Time Code" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTimeCodes"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PAY_TIME_CODE" FilterControlAltText="Filter PAY_TIME_CODE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Pay Time Code"
                                    SortExpression="PAY_TIME_CODE" UniqueName="PAY_TIME_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayTimeCode" runat="server" MaxLength="10" TabIndex="1"
                                            Text='<%# Bind("PAY_TIME_CODE") %>' Width="80%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandPayTimeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayTimeCode" runat="server" ControlToValidate="rtbPayTimeCode"
                                            Display="Dynamic" ErrorMessage="Please enter Pay Time Code" ForeColor="Red" ValidationGroup="valTimeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayTimeCode" runat="server" Text='<%# Eval("PAY_TIME_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True" />
                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescriptions" runat="server" MaxLength="60" TabIndex="2"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" Width="80%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescriptions" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescriptions" runat="server" ControlToValidate="rtbDescriptions"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valTimeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescriptions" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="True" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RATE_FACTOR" DataType="System.Decimal" FilterControlAltText="Filter RATE_FACTOR column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Rate Factor"
                                    SortExpression="RATE_FACTOR" UniqueName="RATE_FACTOR" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbRateFactor" MaxLength="10" runat="server" NumberFormat-DecimalDigits="4"
                                            Text='<%# Bind("RATE_FACTOR") %>' TabIndex="3" Width="80%" NumberFormat-GroupSeparator=""
                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandRateFactor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRateFactor" runat="server" ControlToValidate="rntbRateFactor"
                                            Display="Dynamic" ErrorMessage="Please enter Rate Factor" ForeColor="Red" ValidationGroup="valTimeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRateFactor" runat="server" Text='<%#String.Format("{0:n4}", Eval("RATE_FACTOR")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="W2 Box"
                                    SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbW2TargetBox" runat="server" MaxLength="10" TabIndex="4"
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
                                <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" FilterControlAltText="Filter TAXABLE_FLAG column"
                                    HeaderText="Taxable?" SortExpression="TAXABLE_FLAG" UniqueName="TAXABLE_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTaxableFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbTaxableFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbTaxable" runat="server">
                                            <script type="text/javascript">
                                                function rcbTaxableFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbTaxableFlag" runat="server" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbTaxableFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbTaxableFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPOYER_CONTRIB_FLAG column"
                                    HeaderText="Employer Contrib?" SortExpression="EMPOYER_CONTRIB_FLAG" UniqueName="EMPOYER_CONTRIB_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployerFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployerFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployer" runat="server">
                                            <script type="text/javascript">
                                                function rcbEmployerFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EMPOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EMPOYER_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEmpoyerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmpoyerContribFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEmpoyerContribFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                                    HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployeeFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEmployeeFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployee" runat="server">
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
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_IN_CALENDAR_FLAG" FilterControlAltText="Filter SHOW_IN_CALENDAR_FLAG column"
                                    HeaderText="Show In Calendar?" SortExpression="SHOW_IN_CALENDAR_FLAG" UniqueName="SHOW_IN_CALENDAR_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbShowFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_IN_CALENDAR_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbShowFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbShow" runat="server">
                                            <script type="text/javascript">
                                                function rcbShowFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SHOW_IN_CALENDAR_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SHOW_IN_CALENDAR_FLAG", args.get_item().get_value(), "EqualTo");
                                                }

                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbShowInCalenderFlag" runat="server" Checked='<%# IIF(Eval("SHOW_IN_CALENDAR_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbShowInCalenderFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbShowInCalenderFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_IN_CALENDAR_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WORKED_HOURS_FLAG" FilterControlAltText="Filter WORKED_HOURS_FLAG column"
                                    HeaderText="Worked Hours?" SortExpression="WORKED_HOURS_FLAG" UniqueName="WORKED_HOURS_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWorkedFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("WORKED_HOURS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbWorkedFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbWorked" runat="server">
                                            <script type="text/javascript">
                                                function rcbWorkedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("WORKED_HOURS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("WORKED_HOURS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbWorkedHoursFlag" runat="server" Checked='<%# IF(Eval("WORKED_HOURS_FLAG") Is DBNull.Value, "False", IF(Eval("WORKED_HOURS_FLAG")="Y","True","False")) %>'
                                            TabIndex="9" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbWorkedHoursFlag" runat="server" TabIndex="9" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbWorkedHoursFlag" runat="server" Enabled="false" Checked='<%# IF(Eval("WORKED_HOURS_FLAG") Is DBNull.Value, "False", IF(Eval("WORKED_HOURS_FLAG")="Y","True","False")) %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WAGE_TYPE" FilterControlAltText="Filter WAGE_TYPE column" 
                                    HeaderText="Wage Type" SortExpression="WAGE_TYPE" UniqueName="WAGE_TYPE">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWageType" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("WAGE_TYPE").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbWageType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                <telerik:RadComboBoxItem runat="server" Text="COVID19" Value="COVID19" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbWageType" runat="server">
                                            <script type="text/javascript">
                                                function rcbWageType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("WAGE_TYPE", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("WAGE_TYPE", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbWageType" runat="server" SelectedValue='<%# Bind("WAGE_TYPE") %>'
                                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select"
                                            TabIndex="10" MarkFirstMatch="true" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                <telerik:RadComboBoxItem runat="server" Text="COVID19" Value="COVID19" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandWageType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvWageType" runat="server" ControlToValidate="rcbWageType"
                                            Display="Dynamic" ErrorMessage="Please select Wage Type" ForeColor="Red" ValidationGroup="valTimeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblWageType" runat="server" Text='<%# IIf(Eval("WAGE_TYPE") = "REGULAR", "REGULAR", "COVID19") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNTcolumn"
                                    HeaderText="GL Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            DataValueField="PAY_INT_GL_ID" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" DataTextField="GL_ACCOUNT" TabIndex="11" DropDownWidth="400px"
                                            EmptyMessage="Select" AppendDataBoundItems="true" DataSourceID="edsPayrollInterfaceGL"
                                            Height="200px" Width="80%">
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
                                                        <td valign="top" style="width: 250px;">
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
                                            Display="Dynamic" ErrorMessage="Please select GL Account" ForeColor="red" ValidationGroup="valTimeCodes"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="True" />
                                    <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column"
                                    HeaderText="Description" SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION" UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="320px" Font-Bold="true" />
                                    <ItemStyle Width="320px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_ONLINE_REQ_FLAG" FilterControlAltText="Filter ALLOW_ONLINE_REQ_FLAG column"
                                    HeaderText="Online Request?" SortExpression="ALLOW_ONLINE_REQ_FLAG" UniqueName="ALLOW_ONLINE_REQ_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbOnlineReqFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ALLOW_ONLINE_REQ_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbOnlineReqFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbOnlineReqFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbOnlineReqFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ALLOW_ONLINE_REQ_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ALLOW_ONLINE_REQ_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbOnlineReqFlag" runat="server" Checked='<%# IIf(Eval("ALLOW_ONLINE_REQ_FLAG") = "Y", "True", "False") %>'
                                            TabIndex="12" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbOnlineReqFlag" runat="server" TabIndex="12" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbOnlineReqFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("ALLOW_ONLINE_REQ_FLAG") = "Y", "True", "False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTimeCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Time Code -{0}?"
                                    ConfirmTextFields="PAY_TIME_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsTimeCodes" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PAY_TIME_CODES" OrderBy="it.PAY_TIME_CODE" Include="PAYROLL_INTERFACE_GL">
                        <InsertParameters>
                            <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_IN_CALENDAR_FLAG" DbType="String" />
                            <asp:Parameter Name="WORKED_HOURS_FLAG" DbType="String" DefaultValue="Y" />
                            <asp:Parameter Name="ALLOW_ONLINE_REQ_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_IN_CALENDAR_FLAG" DbType="String" />
                            <asp:Parameter Name="WORKED_HOURS_FLAG" DbType="String" DefaultValue="Y" />
                            <asp:Parameter Name="ALLOW_ONLINE_REQ_FLAG" DbType="String" />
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
