<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckProfilesSetup.aspx.vb"
    Inherits="Admin_CheckProfilesSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCheckProfileSetup" runat="server">
    <telerik:RadScriptManager ID="rsmCheckProfileSetup" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpCheckProfileSetup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCheckProfileSetup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCheckprofileSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCheckprofileSetup" LoadingPanelID="ralpCheckProfileSetup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCheckProfileSetup" runat="server">
            <script language="javascript" type="text/javascript">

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

                function rgCheckProfileSetup_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 140;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgCheckProfileSetup").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgCheckProfileSetup").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgCheckProfileSetup_OnGridCreated($find("<%= rgCheckProfileSetup.ClientID%>"), ' ');
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbPayroll_OnClientBlur(sender, args) {
                    if (sender.get_text() == "")
                        sender.clearSelection();
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table runat="server" id="tblCheckprofileSetup" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCheckProfileSetup" runat="server" DataSourceID="edsCheckProfileSetup"
                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="true" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" Width="100%" AutoGenerateColumns="False">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgCheckProfileSetup_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="valCheckProfileSetup" />
                        <MasterTableView DataSourceID="edsCheckProfileSetup" EditMode="InPlace" CommandItemDisplay="Top"
                            DataKeyNames="CHK_PRO_ID" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Check Profiles Setup" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Check Profiles Setup" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Check Profiles Setup"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCheckProfileSetup"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_SERVICE" FilterControlAltText="Filter PAYROLL_SERVICE column"
                                    HeaderText="Service" SortExpression="PAYROLL_SERVICE" AutoPostBackOnFilter="true"
                                    UniqueName="PAYROLL_SERVICE">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPayService" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAYROLL_SERVICE").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbPayService_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="ASO" Value="ASO" />
                                                <telerik:RadComboBoxItem runat="server" Text="PEO" Value="PEO" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPayService" runat="server">
                                            <script type="text/javascript">
                                                function rcbPayService_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("PAYROLL_SERVICE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("PAYROLL_SERVICE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbPayService" runat="server" SelectedValue='<%# Bind("PAYROLL_SERVICE") %>'
                                            TabIndex="1" Width="90%" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                            MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="ASO" Value="ASO" />
                                                <telerik:RadComboBoxItem runat="server" Text="PEO" Value="PEO" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvPayService" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPayService" runat="server" ErrorMessage="Please select Service"
                                            ValidationGroup="valCheckProfileSetup" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbPayService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaySevice" runat="server" Text='<%# Eval("PAYROLL_SERVICE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="USE_CLIENT_BANK_FLAG" FilterControlAltText="Filter USE_CLIENT_BANK_FLAG column"
                                    HeaderText="Check Printing from Client Account?" SortExpression="USE_CLIENT_BANK_FLAG"
                                    UniqueName="USE_CLIENT_BANK_FLAG">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbUseClientBank" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("USE_CLIENT_BANK_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbUseClientBank_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbUseClientBank" runat="server">
                                            <script type="text/javascript">
                                                function rcbUseClientBank_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("USE_CLIENT_BANK_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("USE_CLIENT_BANK_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkUseClientBankFlag" runat="server" Checked='<%# IIF(Eval("USE_CLIENT_BANK_FLAG")="Y","True","False") %>'
                                            TabIndex="2" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkUseClientBankFlag" runat="server" TabIndex="2" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkUseClientBankFlag" runat="server" Checked='<%# IIF(Eval("USE_CLIENT_BANK_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                        Width="130px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS1.BNK_ACC_CODE" FilterControlWidth="70%"
                                    FilterControlAltText="Filter BANK_ACCOUNTS1.BNK_ACC_CODE column" HeaderText="Payroll"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="BANK_ACCOUNTS1.BNK_ACC_CODE"
                                    UniqueName="BANK_ACCOUNTS1.BNK_ACC_CODE">
                                    <EditItemTemplate>
                                             <telerik:RadComboBox ID="rcbPayroll" runat="server" DataTextField="BNK_ACC_CODE"
                                            SelectedValue='<%# Bind("PAYROLL_BNK_ACC_ID") %>' MarkFirstMatch="true" DataValueField="BNK_ACC_ID"
                                            DataSourceID="sdsBankAccounts" TabIndex="3" DropDownWidth="500px" EmptyMessage="Select"
                                            Width="90%" Height="200px" OnClientKeyPressing="OnClientKeyPressing" OnClientBlur="rcbPayroll_OnClientBlur" Filter="StartsWith"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblHdAccBankId" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblBankAccID" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>   
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayroll" runat="server" Text='<%# Eval("BANK_ACCOUNTS1.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS3.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS3.BNK_ACC_CODE column"
                                    HeaderText="Invol Ded" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS3.BNK_ACC_CODE"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS3.BNK_ACC_CODE">
                                    <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbInvolDed" runat="server" DataTextField="BNK_ACC_CODE"
                                            SelectedValue='<%# Bind("VOL_DED_BNK_ACC_ID") %>' MarkFirstMatch="true" DataValueField="BNK_ACC_ID"
                                            DataSourceID="sdsBankAccounts" TabIndex="4" DropDownWidth="500px" EmptyMessage="Select"
                                            Width="90%" Height="200px" OnClientKeyPressing="OnClientKeyPressing" OnClientBlur="rcbPayroll_OnClientBlur"  Filter="StartsWith"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblHdAccBankId" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblBankAccID" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                              </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvolDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS3.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS2.BNK_ACC_CODE column"
                                    HeaderText="Vendor" SortExpression="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS2.BNK_ACC_CODE">
                                    <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbVendor" runat="server" DataTextField="BNK_ACC_CODE" MarkFirstMatch="true"
                                            SelectedValue='<%# Bind("VENDOR_BNK_ACC_ID") %>' DataValueField="BNK_ACC_ID"
                                            DataSourceID="sdsBankAccounts" DropDownWidth="500px" TabIndex="5" EmptyMessage="Select"
                                            Width="90%" Height="200px" OnClientKeyPressing="OnClientKeyPressing" OnClientBlur="rcbPayroll_OnClientBlur" Filter="StartsWith"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblHdAccBankId" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="display: none;">
                                                            <asp:Label ID="lblBankAccId" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVendor" runat="server" Text='<%# Eval("BANK_ACCOUNTS2.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                    HeaderText="Other Ded" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS.BNK_ACC_CODE">
                                    <EditItemTemplate>                                        
                                          <telerik:RadComboBox ID="rcbOtherDed" runat="server" DataTextField="BNK_ACC_CODE"
                                            SelectedValue='<%# Bind("OTHER_BNK_ACC_ID") %>' DataValueField="BNK_ACC_ID" DataSourceID="sdsBankAccounts"
                                            TabIndex="6" DropDownWidth="500px" EmptyMessage="Select" Width="90%" Height="200px" 
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientBlur="rcbPayroll_OnClientBlur" >
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrAccountNum" runat="server" Text="Account Num"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrAccDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblHdAccBankId" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 110px;">
                                                            <asp:Label ID="lblAccountNum" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NUM") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblAccDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblBankAccId" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblOtherDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCheckProfileSetup"
                                    ConfirmTextFormatString="Are you sure you want to delete the Check Profiles Setup - {0} ?"
                                    ConfirmTextFields="PAYROLL_SERVICE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsCheckProfileSetup" runat="server" DefaultContainerName="AdminPayrollEntities"
                        EnableFlattening="False" EntitySetName="CHECK_PROFILES" EnableInsert="true" EnableDelete="true"
                        EnableUpdate="true" Include="BANK_ACCOUNTS1,BANK_ACCOUNTS2,BANK_ACCOUNTS3,BANK_ACCOUNTS"
                        OrderBy="it.PAYROLL_SERVICE">
                        <InsertParameters>
                            <asp:Parameter Name="USE_CLIENT_BANK_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="USE_CLIENT_BANK_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsBankAccounts" ProviderName="System.Data.OracleClient" runat="server"
                                        SelectCommand="SELECT
  	                                         BNK_ACC_CODE
	                                         , BNK_ACC_NUM
  	                                         , DESCRIPTION
	                                         , BNK_ACC_ID
                                    FROM
                                            BANK_ACCOUNTS
                                    ORDER BY 
                                            BNK_ACC_CODE
                                "></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
