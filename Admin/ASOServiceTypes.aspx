<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ASOServiceTypes.aspx.vb"
    Inherits="Admin_ASOServiceTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmASOServiceTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmASOServiceTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpASOServiceTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramASOServiceTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblASOServiceTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblASOServiceTypes" LoadingPanelID="ralpASOServiceTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbASOServiceTypes" runat="server">
            <script type="text/javascript" language="javascript">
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

                function rgASOServiceTypes_OnGridCreated(sender, args) {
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
                        scrollArea.style.height = decideHt + 17 + "px";
                    }
                    if ($find("rgASOServiceTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgASOServiceTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                function rcbGLAccount_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbGLAccount", "lblGLAccDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblDesc").innerHTML;
                    }
                }

                function rcbGLAccount_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(sender.get_id().replace("rcbGLAccount", "lblGLAccDesc")).innerHTML = "";
                    }
                }

                function ASOService_OnClientKeyPressing(sender, args) {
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblASOServiceTypes" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgASOServiceTypes" runat="server" DataSourceID="edsASOServiceTypes"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        HeaderStyle-Font-Bold="true" Width="100%" AllowFilteringByColumn="false" AllowSorting="true">
                        <ValidationSettings ValidationGroup="VgASOServiceTypes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="rgASOServiceTypes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="edsASOServiceTypes" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="AST_ID" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add ASO Service Type" />
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add ASO Service Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkASOServiceType" runat="server" Text="Add ASO Service Type"
                                                ToolTip="Add ASO Service Type" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ASOEditCommandColumn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DEF_SEQ_NUM" DataType="System.Decimal" FilterControlAltText="Filter DEF_SEQ_NUM column"
                                    HeaderText="Seq" SortExpression="DEF_SEQ_NUM" UniqueName="DEF_SEQ_NUM" FilterControlWidth="60%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSeq" runat="server" Text='<%# Bind("DEF_SEQ_NUM") %>'
                                            NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30"
                                            Width="40px" NumberFormat-DecimalDigits="0" MinValue="0" TabIndex="1" Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfSeq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSeq" runat="server" ControlToValidate="rntbSeq"
                                            Display="Dynamic" ErrorMessage="Please <br /> enter Seq" ForeColor="Red" ValidationGroup="VgASOServiceTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSeq" runat="server" Text='<%# Eval("DEF_SEQ_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ASO_CODE" FilterControlAltText="Filter ASO_CODE column"
                                    HeaderText="ASO Code" SortExpression="ASO_CODE" UniqueName="ASO_CODE" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblASOCode" runat="server" Text='<%# Eval("ASO_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbASOCode" runat="server" Width="120px" MaxLength="10" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("ASO_CODE") %>' Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfASOCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvASOCode" runat="server" Display="Dynamic" ErrorMessage="Please enter ASO Code"
                                            ForeColor="Red" ValidationGroup="VgASOServiceTypes" ControlToValidate="rtbASOCode"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblASOCode" runat="server" Text='<%# Eval("ASO_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="140px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INTERFACE_ACCOUNTS.GL_ACCOUNT" DataType="System.string"
                                    FilterControlAltText="Filter INTERFACE_ACCOUNTS.GL_ACCOUNT column" HeaderText="GL Account"
                                    SortExpression="INTERFACE_ACCOUNTS.GL_ACCOUNT" UniqueName="INTERFACE_ACCOUNTS.GL_ACCOUNT"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGLAccounts" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" DataSourceID="edsGLAccount"
                                            EnableLoadOnDemand="true" AppendDataBoundItems="true" DataTextField="GL_ACCOUNT"
                                            DataValueField="INT_ACC_ID" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            Width="110px" DropDownWidth="500px" EmptyMessage="select" SelectedValue='<%# Bind("INT_ACC_ID") %>'
                                            TabIndex="3" OnClientSelectedIndexChanged="rcbGLAccount_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbGLAccount_OnClientDropDownClosed" Filter="StartsWith"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="ASOService_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table width="460px">
                                                    <tr>
                                                        <td align="left" width="80px">
                                                            <asp:Label ID="lblGLAccountHdr" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="460px">
                                                    <tr>
                                                        <td align="left" width="80px">
                                                            <asp:Label ID="lblGLAccount" runat="server" Text='<%# Eval("GL_ACCOUNT") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfGLAcc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLAcc" runat="server" ControlToValidate="rcbGLAccount"
                                            ErrorMessage="Please select GL Account" ForeColor="Red" ValidationGroup="VgASOServiceTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLAccounts" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="140px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_DRAFT_BY_EDAS" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="50%" HeaderText="ASO Draft?"
                                    SortExpression="DEF_DRAFT_BY_EDAS" UniqueName="DEF_DRAFT_BY_EDAS">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbASODraft" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_DRAFT_BY_EDAS").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbASODraft_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbASODraft" runat="server">
                                            <script type="text/javascript">
                                                function rcbASODraft_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DEF_DRAFT_BY_EDAS", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DEF_DRAFT_BY_EDAS", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbASODraft" runat="server" TabIndex="4" Checked='<%# IF(Eval("DEF_DRAFT_BY_EDAS") Is DBNull.Value, "False", IIF(Eval("DEF_DRAFT_BY_EDAS") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbASODraft" runat="server" Checked='<%# IIF(Eval("DEF_DRAFT_BY_EDAS")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_ADVANCE_DRAFT_DAYS" DataType="System.Int16"
                                    FilterControlAltText="Filter DEF_ADVANCE_DRAFT_DAYS column" HeaderText="Draft Days"
                                    SortExpression="DEF_ADVANCE_DRAFT_DAYS" UniqueName="DEF_ADVANCE_DRAFT_DAYS" FilterControlWidth="50%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDraftDays" runat="server" TabIndex="5" Text='<%# Bind("DEF_ADVANCE_DRAFT_DAYS") %>'
                                            NumberFormat-DecimalDigits="0" MinValue="0" MaxLength="3" Width="40px" Style="text-align: right"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfDraftDays" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDraftDays" runat="server" Display="Dynamic" ErrorMessage="Please enter <br /> Draft Days"
                                            ForeColor="Red" ControlToValidate="rntbDraftDays" ValidationGroup="VgASOServiceTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDraftDays" runat="server" Text='<%# Eval("DEF_ADVANCE_DRAFT_DAYS") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_DRAFT_BY_PAYROLL_PROVIDER" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50%" HeaderText="Pay Draft?" SortExpression="DEF_DRAFT_BY_PAYROLL_PROVIDER"
                                    UniqueName="DEF_DRAFT_BY_PAYROLL_PROVIDER">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPayDraft" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_DRAFT_BY_PAYROLL_PROVIDER").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbPayDraft_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPayDraft" runat="server">
                                            <script type="text/javascript">
                                                function rcbPayDraft_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DEF_DRAFT_BY_PAYROLL_PROVIDER", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DEF_DRAFT_BY_PAYROLL_PROVIDER", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbPayDraft" runat="server" TabIndex="6" Checked='<%# IF(Eval("DEF_DRAFT_BY_PAYROLL_PROVIDER") Is DBNull.Value, "False", IIF(Eval("DEF_DRAFT_BY_PAYROLL_PROVIDER") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbPayDraft" runat="server" Checked='<%# IIF(Eval("DEF_DRAFT_BY_PAYROLL_PROVIDER")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_DOCUMENT_REQUIRED" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50%" HeaderText="Doc Req?" SortExpression="DEF_DOCUMENT_REQUIRED"
                                    UniqueName="DEF_DOCUMENT_REQUIRED">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDocReq" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_DOCUMENT_REQUIRED").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbDocReq_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbDocReq" runat="server">
                                            <script type="text/javascript">
                                                function rcbDocReq_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DEF_DOCUMENT_REQUIRED", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DEF_DOCUMENT_REQUIRED", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbDocReq" runat="server" TabIndex="7" Checked='<%# IF(Eval("DEF_DOCUMENT_REQUIRED") Is DBNull.Value, "False", IIF(Eval("DEF_DOCUMENT_REQUIRED") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbDocReq" runat="server" Checked='<%# IIF(Eval("DEF_DOCUMENT_REQUIRED")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_PAID_OUT" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50%" HeaderText="Paid Out?" SortExpression="DEF_PAID_OUT"
                                    UniqueName="DEF_PAID_OUT">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPaidOut" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_PAID_OUT").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbPaidOut_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPaidOut" runat="server">
                                            <script type="text/javascript">
                                                function rcbPaidOut_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DEF_PAID_OUT", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DEF_PAID_OUT", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbPaidOut" runat="server" TabIndex="8" Checked='<%# IF(Eval("DEF_PAID_OUT") Is DBNull.Value, "False", IIF(Eval("DEF_PAID_OUT") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbPaidOut" runat="server" Checked='<%# IIF(Eval("DEF_PAID_OUT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_PAYMENT_METHOD" FilterControlAltText="Filter DEF_PAYMENT_METHOD column"
                                    HeaderText="Payment Method" SortExpression="DEF_PAYMENT_METHOD" UniqueName="DEF_PAYMENT_METHOD"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFilterPaymentMethod" runat="server" Width="100%" OnClientKeyPressing="ASOService_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_PAYMENT_METHOD").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbFilterPaymentMethod_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                <telerik:RadComboBoxItem runat="server" Text="WIRE" Value="WIRE" />
                                                <telerik:RadComboBoxItem runat="server" Text="ACH" Value="ACH" />
                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPaymentMethod" runat="server">
                                            <script type="text/javascript">
                                                function rcbFilterPaymentMethod_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("DEF_PAYMENT_METHOD", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("DEF_PAYMENT_METHOD", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbPaymentMethod" runat="server" MarkFirstMatch="true" AutoPostBack="false"
                                            SelectedValue='<%# Bind("DEF_PAYMENT_METHOD")%>' Width="115px" TabIndex="9" HighlightTemplatedItems="true"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="ASOService_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" />
                                                <telerik:RadComboBoxItem Text="WIRE" Value="WIRE" />
                                                <telerik:RadComboBoxItem Text="ACH" Value="ACH" />
                                                <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaymentMethod" runat="server" Text='<%# Eval("DEF_PAYMENT_METHOD") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SYSTEM_DEFINED" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50%" HeaderText="System Defined" SortExpression="SYSTEM_DEFINED"
                                    UniqueName="SYSTEM_DEFINED">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSysDef" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SYSTEM_DEFINED").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSysDef_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSysDef" runat="server">
                                            <script type="text/javascript">
                                                function rcbSysDef_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SYSTEM_DEFINED", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SYSTEM_DEFINED", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbSysDef" runat="server" TabIndex="10" Checked='<%# IF(Eval("SYSTEM_DEFINED") Is DBNull.Value, "False", IIF(Eval("SYSTEM_DEFINED") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbSysDef" runat="server" Checked='<%# IIF(Eval("SYSTEM_DEFINED")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEF_INCLUDE_FOR_FEE_CALC" AutoPostBackOnFilter="true"
                                    FilterControlWidth="50%" HeaderText="Fee Calc?" SortExpression="DEF_INCLUDE_FOR_FEE_CALC"
                                    UniqueName="DEF_INCLUDE_FOR_FEE_CALC">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFeeCalc" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ASOService_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_INCLUDE_FOR_FEE_CALC").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbFeeCalc_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbFeeCalc" runat="server">
                                            <script type="text/javascript">
                                                function rcbFeeCalc_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DEF_INCLUDE_FOR_FEE_CALC", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DEF_INCLUDE_FOR_FEE_CALC", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbFeeCalc" runat="server" TabIndex="11" Checked='<%# IF(Eval("DEF_INCLUDE_FOR_FEE_CALC") Is DBNull.Value, "False", IIF(Eval("DEF_INCLUDE_FOR_FEE_CALC") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbFeeCalc" runat="server" Checked='<%# IIF(Eval("DEF_INCLUDE_FOR_FEE_CALC")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" Width="330px" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="12" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="VgASOServiceTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter INTERFACE_ACCOUNTS.DESCRIPTION column"
                                    DataField="INTERFACE_ACCOUNTS.DESCRIPTION" HeaderText="GL Description" SortExpression="INTERFACE_ACCOUNTS.DESCRIPTION"
                                    UniqueName="INTERFACE_ACCOUNTS.DESCRIPTION" DataType="System.String" AutoPostBackOnFilter="true"
                                    FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGLAccDesc" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGLAccDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLAccDescription" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter ASODeleteCommandClmn column"
                                    UniqueName="ASODeleteCommandClmn" ConfirmTextFormatString="Are you sure you want to delete the ASO Code - {0}?"
                                    ConfirmTextFields="ASO_CODE">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsASOServiceTypes" runat="server" DefaultContainerName="AdminASOEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="ASO_SERVICE_TYPES" Include="INTERFACE_ACCOUNTS" OrderBy="it.DEF_SEQ_NUM">
                        <InsertParameters>
                            <asp:Parameter Name="DEF_DRAFT_BY_EDAS" DbType="String" />
                            <asp:Parameter Name="DEF_DRAFT_BY_PAYROLL_PROVIDER" DbType="String" />
                            <asp:Parameter Name="DEF_DOCUMENT_REQUIRED" DbType="String" />
                            <asp:Parameter Name="DEF_PAID_OUT" DbType="String" />
                            <asp:Parameter Name="SYSTEM_DEFINED" DbType="String" />
                            <asp:Parameter Name="DEF_INCLUDE_FOR_FEE_CALC" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DEF_DRAFT_BY_EDAS" DbType="String" />
                            <asp:Parameter Name="DEF_DRAFT_BY_PAYROLL_PROVIDER" DbType="String" />
                            <asp:Parameter Name="DEF_DOCUMENT_REQUIRED" DbType="String" />
                            <asp:Parameter Name="DEF_PAID_OUT" DbType="String" />
                            <asp:Parameter Name="SYSTEM_DEFINED" DbType="String" />
                            <asp:Parameter Name="DEF_INCLUDE_FOR_FEE_CALC" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsGLAccount" runat="server" DefaultContainerName="AdminASOEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.GL_ACCOUNT" EnableInsert="True"
                        EnableUpdate="false" EntitySetName="INTERFACE_ACCOUNTS">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
