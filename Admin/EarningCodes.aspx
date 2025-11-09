<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EarningCodes.aspx.vb" Inherits="Admin_EarningCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmEarningCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEarningCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEarningCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEarningCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEarningCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEarningCodes" LoadingPanelID="ralpEarningCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEarningCodes" runat="server">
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

                function rgEarningCodes_OnGridCreated(sender, args) {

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
                    if ($find("rgEarningCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEarningCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgEarningCodes_OnGridCreated($find("<%= rgEarningCodes.ClientID%>"), ' ');
                }

                function rcbGLAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        var lblGLDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblDescription").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbGLAccount", "lblInsGLDescription")).innerHTML = lblGLDescription;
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
        <table id="tblEarningCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEarningCodes" runat="server" DataSourceID="edsEarningCodes"
                        GroupPanelPosition="Top" AllowSorting="True" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valEarningCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="3">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgEarningCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="EARNING_ID" DataSourceID="edsEarningCodes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Earning Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Earning Code" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Earning Code" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditEarningCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="EARNING_CODE" FilterControlAltText="Filter EARNING_CODE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Earning Code"
                                    SortExpression="EARNING_CODE" UniqueName="EARNING_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEarningCode" runat="server" MaxLength="10" TabIndex="1"
                                            Text='<%# Bind("EARNING_CODE") %>' Width="80%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandEarningCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEarningCode" runat="server" ControlToValidate="rtbEarningCode"
                                            Display="Dynamic" ErrorMessage="Please enter Earning Code" ForeColor="Red" ValidationGroup="valEarningCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEarningCode" runat="server" Text='<%# Eval("EARNING_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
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
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valEarningCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescriptions" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="True" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" FilterControlAltText="Filter TAXABLE_FLAG column"
                                    HeaderText="Taxable?" SortExpression="TAXABLE_FLAG" UniqueName="TAXABLE_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTaxableFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbTaxableFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true">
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
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbTaxableFlag" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbTaxableFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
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
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmployerContribFlag" runat="server" TabIndex="4" />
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
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEmployeeContribFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WAGE_TYPE" FilterControlAltText="Filter WAGE_TYPE column"
                                    HeaderText="Wage Type" SortExpression="WAGE_TYPE" UniqueName="WAGE_TYPE">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWageType" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("WAGE_TYPE").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbWageType_OnClientSelectedIndexChanged"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                <telerik:RadComboBoxItem runat="server" Text="SUPPLEMENTAL" Value="SUPPLEMENTAL" />
                                                <telerik:RadComboBoxItem runat="server" Text="COVID19" Value="COVID19" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbWageType" runat="server">
                                            <script type="text/javascript">
                                                function rcbWageType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("WAGE_TYPE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("WAGE_TYPE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbWageType" runat="server" SelectedValue='<%# Bind("WAGE_TYPE") %>'
                                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select"
                                            TabIndex="6" MarkFirstMatch="true" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                <telerik:RadComboBoxItem runat="server" Text="SUPPLEMENTAL" Value="SUPPLEMENTAL" />
                                                <telerik:RadComboBoxItem runat="server" Text="COVID19" Value="COVID19" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandWageType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvWageType" runat="server" ControlToValidate="rcbWageType"
                                            Display="Dynamic" ErrorMessage="Please select Wage Type" ForeColor="Red" ValidationGroup="valEarningCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblWageType" runat="server" Text='<%# IIf(Eval("WAGE_TYPE") = "REGULAR", "REGULAR", IIf(Eval("WAGE_TYPE") = "SUPPLEMENTAL", "SUPPLEMENTAL", "COVID19")) %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="W2 Box"
                                    SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbW2Box" runat="server" MaxLength="10" TabIndex="7" Text='<%# Bind("W2_TARGET_BOX") %>'
                                            Style="text-transform: uppercase" Width="70%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblW2Box" runat="server" Text='<%# Eval("W2_TARGET_BOX") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="IN_OUT_EARN_FLAG" FilterControlAltText="Filter IN_OUT_EARN_FLAG column"
                                    HeaderText="In/Out?" SortExpression="IN_OUT_EARN_FLAG" UniqueName="IN_OUT_EARN_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("IN_OUT_EARN_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("IN_OUT_EARN_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("IN_OUT_EARN_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInOutEarnFlag" runat="server" Checked='<%# IIF(Eval("IN_OUT_EARN_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbInOutEarnFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInOutEarnFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("IN_OUT_EARN_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TIPS_FLAG" FilterControlAltText="Filter TIPS_FLAG column"
                                    HeaderText="Tips?" SortExpression="TIPS_FLAG" UniqueName="TIPS_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTipsFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TIPS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbTipsFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbTipsFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbTipsFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("TIPS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("TIPS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbTipsFlag" runat="server" Checked='<%# IIF(Eval("TIPS_FLAG")="Y","True","False") %>'
                                            TabIndex="9" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbTipsFlag" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbTipsFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("TIPS_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="True"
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
                                        <telerik:RadScriptBlock ID="rsbNonFlag" runat="server">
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
                                            TabIndex="10" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbNonCashEarnFlag" runat="server" TabIndex="10" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbNonCashEarnFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("NONCASH_EARN_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNTcolumn"
                                    HeaderText="GL Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            DataValueField="PAY_INT_GL_ID" HighlightTemplatedItems="true" Filter="StartsWith"
                                            DataTextField="GL_ACCOUNT" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            TabIndex="11" DropDownWidth="350px" EmptyMessage="Select" AppendDataBoundItems="true"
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
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblIntId" runat="server" Text='<%# Eval("PAY_INT_GL_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandGlAccount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGlAccount" runat="server" ControlToValidate="rcbGLAccount"
                                            Display="Dynamic" ErrorMessage="Please select GL Account" ForeColor="red" ValidationGroup="valEarningCodes"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="True" />
                                    <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTIONcolumn"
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
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteEarningCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Earning Code - {0}?"
                                    ConfirmTextFields="EARNING_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEarningCodes" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="EARNINGS" OrderBy="it.EARNING_CODE" Include="PAYROLL_INTERFACE_GL">
                        <InsertParameters>
                            <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="IN_OUT_EARN_FLAG" DbType="String" />
                            <asp:Parameter Name="TIPS_FLAG" DbType="String" />
                            <asp:Parameter Name="NONCASH_EARN_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                            <asp:Parameter Name="IN_OUT_EARN_FLAG" DbType="String" />
                            <asp:Parameter Name="TIPS_FLAG" DbType="String" />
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
