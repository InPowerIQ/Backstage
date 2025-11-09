<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalTxnRuleTypes.aspx.vb"
    Inherits="Admin_PortalTxnRuleTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formRulTyp" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalTxnRuleTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPortalTxnRuleTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPortalTxnRuleTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPortalTxnRuleTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPortalTxnRuleTypes" LoadingPanelID="ralpPortalTxnRuleTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortalTxnRuleTypes" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                //  Redirect To WelcomeScreen
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function GridCreated(sender, args) {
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
                    var otherCtrlHt = 460;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgPortalTxnRuleTypes") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgPortalTxnRuleTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPortalTxnRuleTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgPortalTxnsTypes") {

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgPortalTxnsTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPortalTxnsTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgPortalTxnRuleValues") {

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgPortalTxnRuleValues").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPortalTxnRuleValues").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                window.onresize = function () {
                    GridCreated($find("<%= rgPortalTxnRuleTypes.ClientID%>"), ' ');
                    GridCreated($find("<%= rgPortalTxnRuleValues.ClientID%>"), ' ');
                    GridCreated($find("<%= rgPortalTxnsTypes.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function AddNewRecord_OnClientClick(sender, args) {
                    if ($find("<%= rgPortalTxnRuleTypes.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Eligibility Rule before adding Value.");
                        return false;
                    }
                }

                function rgPortalTxnRuleValues_OnCommand(sender, args) {
                    if (args.get_commandName == "PerformInsert") {
                        if ($find("<%= rgPortalTxnRuleTypes.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select Eligibility Rule before adding Value.");
                            return false;
                        }
                    }

                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valAllowedValues")) {
                            args.set_cancel(true);
                        }
                    }

                    if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }               
             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortalTxnRuleTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalTxnsTypes" runat="server" AllowFilteringByColumn="false"
                        AllowSorting="True" CellSpacing="0" GridLines="None" DataSourceID="edsPortalTxnTypes"
                        Width="590px">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" DataKeyNames="PORT_TXN_TYPE_ID"
                            DataSourceID="edsPortalTxnTypes" CommandItemDisplay="top">
                            <CommandItemSettings ShowAddNewRecordButton="true" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblAdminNewaTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                        </td>
                                        <td style="white-space: nowrap;">
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkAdmPrtTxnTypesClrFiltr" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkAdmPortTxnTypesShwFiltr" runat="server" Text="Show Filter"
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
                                <telerik:GridBoundColumn AutoPostBackOnFilter="True" DataField="PORT_TXN_TYPE_CODE"
                                    FilterControlAltText="Filter PORT_TXN_TYPE_CODE column" HeaderText="Txn Type"
                                    SortExpression="PORT_TXN_TYPE_CODE" UniqueName="PORT_TXN_TYPE_CODE" AllowFiltering="true"
                                    FilterControlWidth="120px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn AutoPostBackOnFilter="True" AllowFiltering="true" DataField="DESCRIPTION"
                                    FilterControlAltText="Filter DESCRIPTION column" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" FilterControlWidth="250px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="380px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="380px" Wrap="true" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalTxnRuleTypes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        AllowSorting="True" CellSpacing="0" DataSourceID="edsPortalTxnRuleTypes" GridLines="None"
                        Width="840px">
                        <ValidationSettings ValidationGroup="valEligibilityRules" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                            <ClientEvents OnGridCreated="GridCreated" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="PORT_TXN_RUL_TYP_ID" DataSourceID="edsPortalTxnRuleTypes" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Rule" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblPortalTxnRulTyp" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Rule" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Rule"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPrtTxnRulTypClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPrtTxnRulTypShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditEligibilityRules column"
                                    UniqueName="EditEligibilityRules">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PORT_TXN_RUL_TYP_SEQ" DataType="System.Int16"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter PORT_TXN_RUL_TYP_SEQ column"
                                    HeaderText="Seq" SortExpression="PORT_TXN_RUL_TYP_SEQ" UniqueName="PORT_TXN_RUL_TYP_SEQ"
                                    FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbPortTxnRulTypSeq" runat="server" Type="Number"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="0" MaxLength="4" Text='<%# Bind("PORT_TXN_RUL_TYP_SEQ") %>'
                                            Width="90%" TabIndex="1" MinValue="0">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandPortTxnRulTypSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortTxnRulTypSeq" runat="server" ControlToValidate="rntbPortTxnRulTypSeq"
                                            Display="Dynamic" ErrorMessage="<br/>Please <br/> enter<br/> Sequence" ForeColor="Red"
                                            ValidationGroup="valEligibilityRules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPortTxnRulTypSeq" runat="server" Text='<%# Eval("PORT_TXN_RUL_TYP_SEQ") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataField="PORT_TXN_RUL_TYP_CODE"
                                    FilterControlAltText="Filter PORT_TXN_RUL_TYP_CODE column" HeaderText="Rule Type"
                                    SortExpression="PORT_TXN_RUL_TYP_CODE" UniqueName="PORT_TXN_RUL_TYP_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPortTxnRulTypCode" runat="server" Text='<%# Bind("PORT_TXN_RUL_TYP_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Width="90%" TabIndex="2"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandTxnRulTypCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortTxnRulTypCode" runat="server" ControlToValidate="rtbPortTxnRulTypCode"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Rule Type" ForeColor="Red"
                                            ValidationGroup="valEligibilityRules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPortTxnRulTypCode" runat="server" Text='<%# Eval("PORT_TXN_RUL_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPortTxnRulTypeDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Width="90%" TabIndex="3"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandPortTxnRulTypeDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortTxnRulTypeDesc" runat="server" ControlToValidate="rtbPortTxnRulTypeDesc"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                            ValidationGroup="valEligibilityRules"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPortTxnRulTypeDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VALUE_REQUIRED_FLAG" AllowFiltering="true"
                                    FilterControlAltText="Filter VALUE_REQUIRED_FLAG column" FilterControlWidth="90%"
                                    AllowSorting="true" SortExpression="VALUE_REQUIRED_FLAG" HeaderText="Req?" UniqueName="VALUE_REQUIRED_FLAG">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkValueReqFlag" runat="server" Checked='<%# IIF(Eval("VALUE_REQUIRED_FLAG")="Y","True","False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkValueReqFlag" runat="server" Checked='<%# IIF(Eval("VALUE_REQUIRED_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkValueReqFlag" runat="server" Checked="true" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbValueFlg" runat="server" MaxLength="5" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("VALUE_REQUIRED_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbValueFlg_OnClientSelectedIndexChanged" Width="45px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAdjFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbValueFlg_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("VALUE_REQUIRED_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("VALUE_REQUIRED_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteEligibilityRule column"
                                    ConfirmTextFormatString="Are you sure you want to delete the Rule - {0}?" ConfirmTextFields="PORT_TXN_RUL_TYP_CODE"
                                    UniqueName="DeleteEligibilityRule">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalTxnRuleValues" runat="server" CellSpacing="0" DataSourceID="edsPortalTxnRuleValues"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" AllowSorting="True" Width="500px">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="valAllowedValues" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                            <ClientEvents OnCommand="rgPortalTxnRuleValues_OnCommand" OnGridCreated="GridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_RUL_VAL_ID" DataSourceID="edsPortalTxnRuleValues"
                            AllowMultiColumnSorting="True" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Allowed Value" />
                            <CommandItemTemplate>
                                <table id="tblPortTxnRulVal" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Allowed Value" CommandName="InitInsert" OnClientClick="return AddNewRecord_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Allowed Value"
                                                OnClientClick="return AddNewRecord_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkAdmPrtTxnValuesClrFiltr" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkAdmPortTxnValueShwFiltr" runat="server" Text="Show Filter"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAllowedValues">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PORT_RUL_VAL_SEQ" AutoPostBackOnFilter="true"
                                    DataType="System.Int16" FilterControlAltText="Filter PORT_RUL_VAL_SEQ column"
                                    HeaderText="Seq" SortExpression="PORT_RUL_VAL_SEQ" UniqueName="PORT_RUL_VAL_SEQ"
                                    FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbPortalTxnRuleValueSeq" runat="server" Type="Number"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="0" MaxLength="4" Text='<%# Bind("PORT_RUL_VAL_SEQ") %>'
                                            Width="90%" TabIndex="1">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandPortTxnRulTypSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortalTxnRuleValueSeq" runat="server" ControlToValidate="rntbPortalTxnRuleValueSeq"
                                            Display="Dynamic" ErrorMessage="<br/>Please <br/>enter<br/> Sequence" ForeColor="Red"
                                            ValidationGroup="valAllowedValues"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPortalTxnRuleValueSeq" runat="server" SkinID="NoBold" Text='<%# Eval("PORT_RUL_VAL_SEQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <%-- <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbPortalTxnRuleValueSeq" runat="server" Type="Number"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="0" MaxLength="4" Value="0" Width="90%" TabIndex="1"
                                            MinValue="0">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandPortTxnRulTypSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortalTxnRuleValueSeq" runat="server" ControlToValidate="rntbPortalTxnRuleValueSeq"
                                            Display="Dynamic" ErrorMessage="<br/>Please <br/>enter<br/> Sequence" ForeColor="Red"
                                            ValidationGroup="valAllowedValues"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>--%>
                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOWED_RUL_VALUE" FilterControlAltText="Filter ALLOWED_RUL_VALUE column"
                                    HeaderText="Value" SortExpression="ALLOWED_RUL_VALUE" UniqueName="ALLOWED_RUL_VALUE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPortalTxnRuleValue" runat="server" MaxLength="30" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("ALLOWED_RUL_VALUE") %>'
                                            Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandPortalTxnRuleValue" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPortalTxnRuleValue" runat="server" ControlToValidate="rtbPortalTxnRuleValue"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Value" ForeColor="Red" ValidationGroup="valAllowedValues"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPortalTxnRuleValue" runat="server" SkinID="NoBold" Text='<%# Bind("ALLOWED_RUL_VALUE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Allowed Value - {0} ?"
                                    ConfirmTextFields="ALLOWED_RUL_VALUE" UniqueName="DeleteAllowedValues">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
                <td align="center">
                    <asp:EntityDataSource ID="edsPortalTxnTypes" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableFlattening="False" EntitySetName="PORTAL_TXN_TYPES" OrderBy="it.PORT_TXN_TYPE_CODE">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPortalTxnRuleTypes" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PORTAL_TXN_RULE_TYPES" OrderBy="it.PORT_TXN_RUL_TYP_SEQ" OnInserting="edsPortalTxnRuleTypes_CUDFunction"
                        OnUpdating="edsPortalTxnRuleTypes_CUDFunction">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgPortalTxnsTypes" DbType="Int32" Name="PORT_TXN_TYPE_ID"
                                PropertyName="SelectedValue" />
                            <asp:Parameter Name="VALUE_REQUIRED_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="VALUE_REQUIRED_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPortalTxnRuleValues" runat="server" DefaultContainerName="AdminPortalEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PORTAL_TXN_RULE_VALUES" OrderBy="it.PORT_RUL_VAL_SEQ" OnInserting="edsPortalTxnRuleValues_CUDFunction"
                        OnUpdating="edsPortalTxnRuleValues_CUDFunction">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgPortalTxnRuleTypes" DbType="Int32" Name="PORT_TXN_RUL_TYP_ID"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
