<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SystemLevelPayrollRecipients.aspx.vb"
    Inherits="Admin_SystemLevelPayrollRecipients" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmSystemlevelPayrollRecipients" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmSystemlevelPayrollRecipients" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSystemlevelPayrollRecipients" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSystemlevelPayrollRecipients" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSystemlevelPayrollRecipients">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSystemlevelPayrollRecipients" LoadingPanelID="ralpSystemlevelPayrollRecipients" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSystemlevelPayrollRecipients" runat="server">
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

                function rgSystemlevelPayrollRecipients_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 185;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                window.onresize = function () {
                    rgSystemlevelPayrollRecipients_OnGridCreated($find("<%= rgSystemlevelPayrollRecipients.ClientID%>"), ' ');
                }

                function OnClientKeyPressing(sender, args) {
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
                             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSystemlevelPayrollRecipients" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgSystemlevelPayrollRecipients" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        AllowSorting="True" DataSourceID="edsSystemlevelPayrollRecipients" Width="100%"
                        GroupPanelPosition="Top">
                        <ValidationSettings ValidationGroup="ValSystemlevelPayrollRecipients" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgSystemlevelPayrollRecipients_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="SYS_PAY_REC_ID"
                            DataSourceID="edsSystemlevelPayrollRecipients" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add System Level Payroll Recipient" />
                            <CommandItemTemplate>
                                <table width="100%" runat="server">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add System Level Payroll Recipient" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add System Level Payroll Recipient"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSystemlevelPayrollRecipients"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISBURSE_METHOD" FilterControlAltText="Filter DISBURSE_METHOD column"
                                    HeaderText="Disburse Method" SortExpression="DISBURSE_METHOD" UniqueName="DISBURSE_METHOD"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDisburseMethod" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISBURSE_METHOD").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbDisburseMethod_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                <telerik:RadComboBoxItem runat="server" Text="ACH" Value="ACH" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbDisburseMethod" runat="server">
                                            <script type="text/javascript">
                                                function rcbDisburseMethod_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("DISBURSE_METHOD", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("DISBURSE_METHOD", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbDisburseMethod" runat="server" Width="80%" SelectedValue='<%# Bind("DISBURSE_METHOD") %>'
                                            Filter="StartsWith" MarkFirstMatch="true" TabIndex="1" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="ACH" Value="ACH" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandDisburseMethod" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDisburseMethod" runat="server" ControlToValidate="rcbDisburseMethod"
                                            Display="Dynamic" ErrorMessage="Please select Disburse Method" ForeColor="Red"
                                            ValidationGroup="ValSystemlevelPayrollRecipients"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisburseMethod" runat="server" Text='<%# Eval("DISBURSE_METHOD") %>'
                                            SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RECIPIENT_TYPE" FilterControlAltText="Filter RECIPIENT_TYPE column"
                                    HeaderText="Recipient Type" SortExpression="RECIPIENT_TYPE" UniqueName="RECIPIENT_TYPE"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbRecipientType" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RECIPIENT_TYPE").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbRecipientType_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHILD SUPPORT" Value="CHILDSUPPORT" />
                                                <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbRecipientType" runat="server">
                                            <script type="text/javascript">
                                                function rcbRecipientType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("RECIPIENT_TYPE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("RECIPIENT_TYPE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbRecipientType" runat="server" SelectedValue='<%# Bind("RECIPIENT_TYPE") %>'
                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                            TabIndex="2" Width="95%">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHILD SUPPORT" Value="CHILDSUPPORT" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandRecipientType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRecipientType" runat="server" ControlToValidate="rcbRecipientType"
                                            Display="Dynamic" ErrorMessage="Please select Recipient Type" ForeColor="Red"
                                            ValidationGroup="ValSystemlevelPayrollRecipients"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRecipientType" runat="server" Text='<%# Eval("RECIPIENT_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYEE_SHORT_NAME" FilterControlAltText="Filter PAYEE_SHORT_NAME column"
                                    HeaderText="Payee Code" SortExpression="PAYEE_SHORT_NAME" UniqueName="PAYEE_SHORT_NAME"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayeeShortName" runat="server" MaxLength="10" Text='<%# Bind("PAYEE_SHORT_NAME") %>'
                                            Width="80%" TabIndex="3" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandPayeeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayeeCode" runat="server" ControlToValidate="rtbPayeeShortName"
                                            Display="Dynamic" ErrorMessage="Please enter Payee Code" ForeColor="Red" ValidationGroup="ValSystemlevelPayrollRecipients"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayeeShortName" runat="server" Text='<%# Eval("PAYEE_SHORT_NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYEE_FULL_NAME" FilterControlAltText="Filter PAYEE_FULL_NAME column"
                                    HeaderText="Payee Full Name" SortExpression="PAYEE_FULL_NAME" UniqueName="PAYEE_FULL_NAME"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayeefullname" runat="server" Width="90%" Text='<%# Bind("PAYEE_FULL_NAME") %>'
                                            MaxLength="40" TabIndex="4" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandPayeefullname" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayeeFullName" runat="server" ControlToValidate="rtbPayeefullname"
                                            Display="Dynamic" ErrorMessage="Please enter Payee Full Name " ForeColor="Red"
                                            ValidationGroup="ValSystemlevelPayrollRecipients"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayeefullName" runat="server" Text='<%# Eval("PAYEE_FULL_NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                    HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                    FilterControlWidth="80%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffectiveDate" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                            Width="80%" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800">
                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="5">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblMandEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                            Display="Dynamic" ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="ValSystemlevelPayrollRecipients"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                    HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="80%" MaxDate="01-01-3000"
                                            MinDate="01-01-1800" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                            <DateInput ID="diTerminationDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="6">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <br />
                                        <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpTerminationDate"
                                            ControlToCompare="rdpEffectiveDate" Operator="GreaterThan" ErrorMessage="Term Date should be <br> greater than Eff Date"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="ValSystemlevelPayrollRecipients">
                                        </asp:CompareValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTerminationDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                                    HeaderText="Address 1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS1") %>'
                                            Width="95%" TabIndex="7" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS1") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                                    HeaderText="Address 2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbADDRESS2" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS2") %>'
                                            Width="95%" TabIndex="8" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblADDRESS2" runat="server" Text='<%# Eval("ADDRESS2") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                    HeaderText="City" SortExpression="CITY" UniqueName="CITY" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCITY" runat="server" MaxLength="40" Text='<%# Bind("CITY") %>'
                                            Width="80%" TabIndex="9" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCITY" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="State"
                                    SortExpression="STATE" UniqueName="STATE" FilterControlWidth="40%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbState" runat="server" MaxLength="2" Text='<%# Bind("STATE") %>'
                                            Width="80%" TabIndex="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                    HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbZip" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("ZIP") %>' Width="80%" TabIndex="11" MaxLength="10">
                                        </telerik:RadTextBox>                                       
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACCOUNT_TYPE" FilterControlAltText="Filter ACCOUNT_TYPE column"
                                    HeaderText="Account Type" SortExpression="ACCOUNT_TYPE" UniqueName="ACCOUNT_TYPE"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAccountType" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACCOUNT_TYPE").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbAccountType_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHECKING" Value="CHECKING" />
                                                <telerik:RadComboBoxItem runat="server" Text="SAVING" Value="SAVING" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAccountType" runat="server">
                                            <script type="text/javascript">
                                                function rcbAccountType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("ACCOUNT_TYPE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("ACCOUNT_TYPE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAccountType" runat="server" SelectedValue='<%# Bind("ACCOUNT_TYPE") %>'
                                            Width="90%" TabIndex="12" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="CHECKING" Value="CHECKING" />
                                                <telerik:RadComboBoxItem runat="server" Text="SAVING" Value="SAVING" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccountType" runat="server" Text='<%# Eval("ACCOUNT_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_NAME" FilterControlAltText="Filter BANK_NAME column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Bank Name"
                                    SortExpression="BANK_NAME" UniqueName="BANK_NAME" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBankName" runat="server" MaxLength="40" Text='<%# Bind("BANK_NAME") %>'
                                            Width="90%" TabIndex="13" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBankName" runat="server" Text='<%# Eval("BANK_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACCOUNT_NUMBER" FilterControlAltText="Filter ACCOUNT_NUMBER column"
                                    HeaderText="Account Number" SortExpression="ACCOUNT_NUMBER" UniqueName="ACCOUNT_NUMBER"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAccountNumber" runat="server" MaxLength="20" Width="90%"
                                            Text='<%# Bind("ACCOUNT_NUMBER") %>' TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccountNumber" runat="server" Text='<%# Eval("ACCOUNT_NUMBER") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ROUTING_NUMBER" FilterControlAltText="Filter ROUTING_NUMBER column"
                                    HeaderText="Routing Number" SortExpression="ROUTING_NUMBER" UniqueName="ROUTING_NUMBER"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRoutingNumber" runat="server" MaxLength="20" Text='<%# Bind("ROUTING_NUMBER") %>'
                                            Width="90%" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRoutingNumber" runat="server" Text='<%# Eval("ROUTING_NUMBER") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDITIONAL_INSTRUCTIONS" FilterControlAltText="Filter ADDITIONAL_INSTRUCTIONS column"
                                    HeaderText="Additional Instructions" SortExpression="ADDITIONAL_INSTRUCTIONS"
                                    UniqueName="ADDITIONAL_INSTRUCTIONS" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAdditionalInstructions" runat="server" TextMode="MultiLine"
                                            Text='<%# Bind("ADDITIONAL_INSTRUCTIONS") %>' Width="95%" MaxLength="4000" TabIndex="16">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <telerik:RadTextBox ID="rtbAdditionalInstructions" runat="server" TextMode="MultiLine"
                                            ReadOnly="true" Text='<%# Eval("ADDITIONAL_INSTRUCTIONS") %>' Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" Height="20px">
                                        </telerik:RadTextBox>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the System Level Payroll Recipient - {0}?"
                                    ConfirmTextFields="PAYEE_SHORT_NAME" UniqueName="DeleteSystemPayRecipients">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsSystemlevelPayrollRecipients" runat="server" DefaultContainerName="AdminPayrollEntities"
                        EnableFlattening="False" EnableDelete="true" EnableInsert="true" EnableUpdate="true"
                        EntitySetName="SYSTEM_PAY_RECIPIENTS" OrderBy="it.EFFECTIVE_DATE DESC">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
