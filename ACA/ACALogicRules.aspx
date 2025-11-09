<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACALogicRules.aspx.vb" Inherits="ACA_ACALogicRules" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmACALogicRules" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACALogicRules" runat="server" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACALogicRules" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rjmACALogicRules" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACALogicRules">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACALogicRules" LoadingPanelID="ralpACALogicRules" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACALogicRules" runat="server">
            <script type="text/javascript">
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ACALogicRules_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgACALogicRules_GridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.7;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rcbACACoverageCode_OnClientDropDownClosed(sender, args) {
                    var SelectedText = "";
                    var SelectedValue = "";
                    for (var item = 0; item < sender.get_items().get_count(); item++) {
                        if ($telerik.findElement(sender.get_items().getItem(item)._element, "cbACACov").checked == true)
                            if (SelectedText == "") {
                                SelectedText = $telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACACovCode").innerHTML;
                                SelectedValue = $telerik.findElement(sender.get_items().getItem(item)._element, "lblACACovID").innerHTML;
                            }
                            else {
                                SelectedText = SelectedText + "," + $telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACACovCode").innerHTML;
                                SelectedValue = SelectedValue + "," + $telerik.findElement(sender.get_items().getItem(item)._element, "lblACACovID").innerHTML;
                            }
                    }
                    sender.set_text(SelectedText);
                    document.getElementById("<%= hfCovId.ClientID %>").value = SelectedValue;
                }

                function rcbACASafeCode_OnClientDropDownClosed(sender, args) {
                    var SelectedText = "";
                    var SelectedValue = "";
                    for (var item = 0; item < sender.get_items().get_count(); item++) {
                        if ($telerik.findElement(sender.get_items().getItem(item)._element, "cbSafeHarbor").checked == true)
                            if (SelectedText == "") {
                                SelectedText = $telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACASafCode").innerHTML;
                                SelectedValue = $telerik.findElement(sender.get_items().getItem(item)._element, "lblSafeHarborID").innerHTML;
                            }
                            else {
                                SelectedText = SelectedText + "," + $telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACASafCode").innerHTML;
                                SelectedValue = SelectedValue + "," + $telerik.findElement(sender.get_items().getItem(item)._element, "lblSafeHarborID").innerHTML;
                            }
                    }
                    sender.set_text(SelectedText);
                    document.getElementById("<%= hfSafeHarborId.ClientID %>").value = SelectedValue;
                }

                function rcbACASafeCode_OnClientDropDownOpened(sender, args) {
                    var SelectedText = sender.get_text();
                    var SafeCode = SelectedText.split(",");
                    for (var textItem = 0; textItem < SelectedText.split(",").length; textItem++) {
                        for (var item = 0; item < sender.get_items().get_count(); item++) {
                            if (($telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACASafCode").innerHTML).trim() == SafeCode[textItem].trim())
                                $telerik.findElement(sender.get_items().getItem(item)._element, "cbSafeHarbor").checked = true;
                        }
                    }
                }

                function rgACALogicRules_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgACALogicRules")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rcbACACoverageCode_OnClientDropDownOpened(sender, args) {
                    var SelectedText = sender.get_text();
                    var ACACovCode = SelectedText.split(",");
                    for (var textItem = 0; textItem < SelectedText.split(",").length; textItem++) {
                        for (var item = 0; item < sender.get_items().get_count(); item++) {
                            if (($telerik.findElement(sender.get_items().getItem(item)._element, "lblItemACACovCode").innerHTML).trim() == ACACovCode[textItem].trim())
                                $telerik.findElement(sender.get_items().getItem(item)._element, "cbACACov").checked = true;
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblACALogicRules" cellpadding="0" cellspacing="0" runat="server" width="100%"
            style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgACALogicRules" runat="server" AllowFilteringByColumn="false"
                        AllowPaging="true" PagerStyle-AlwaysVisible="true" DataSourceID="sdsACALogicRules"
                        PageSize="10" GroupPanelPosition="Top" AllowSorting="True" Width="100%">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="vgACALogicRules" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" ScrollHeight="190px" />
                            <ClientEvents OnGridCreated="rgACALogicRules_GridCreated" OnCommand="rgACALogicRules_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="aca_log_rul_id,CvgId,SafeHarborId"
                            CommandItemDisplay="Top" EditMode="InPlace" DataSourceID="sdsACALogicRules" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add ACA Logic Rule" />
                            <CommandItemTemplate>
                                <table id="tblCmdItmTmplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add ACA Logic Rule" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddACALogicRule" runat="server" Text="Add ACA Logic Rule"
                                                CommandName="InitInsert" ToolTip="Add ACA Logic Rule" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ACALogicRulesEdit"
                                    HeaderStyle-Width="60px">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="aca_log_rul_id" HeaderText="Logic Rule ID"
                                    UniqueName="aca_log_rul_id" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                    SortExpression="aca_log_rul_id">
                                    <ItemTemplate>
                                        <asp:Label ID="lblLogicRuleID" runat="server" Text='<%# Eval("aca_log_rul_id") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fte_equivalent_type" HeaderText="FTE Equivalent Type"
                                    UniqueName="fte_equivalent_type" FilterControlWidth="75%" AutoPostBackOnFilter="true"
                                    SortExpression="fte_equivalent_type">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFTE" runat="server" Width="100%" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("fte_equivalent_type").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbFTE_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="SMALL" Value="SMALL" />
                                                <telerik:RadComboBoxItem Text="LARGE" Value="LARGE" />
                                                <telerik:RadComboBoxItem Text="ANY" Value="ANY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbFTE" runat="server">
                                            <script type="text/javascript">
                                                function rcbFTE_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("fte_equivalent_type", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("fte_equivalent_type", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFTEEquivalentType" runat="server" Text='<%# Eval("fte_equivalent_type") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbFTEEquivalentType" runat="server" Filter="StartsWith"
                                            TabIndex="1" SelectedValue='<%# Bind("fte_equivalent_type") %>' Width="100%"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="SMALL" Text="SMALL" />
                                                <telerik:RadComboBoxItem runat="server" Value="LARGE" Text="LARGE" />
                                                <telerik:RadComboBoxItem runat="server" Value="ANY" Text="ANY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CvgCode" FilterControlAltText="Filter CvgCode column"
                                    HeaderText="Coverage Code" SortExpression="CvgCode" UniqueName="CvgCode" FilterControlWidth="60%"
                                    AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFrmTypCode" runat="server" SkinID="NoBold" Text='<%# Eval("CvgCode") %>'></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbACACoverageCode" runat="server" Width="100%" DropDownWidth="500px"
                                            OnClientDropDownOpened="rcbACACoverageCode_OnClientDropDownOpened" Text='<%# Eval("CvgCode") %>'
                                            TabIndex="2" OnClientDropDownClosed="rcbACACoverageCode_OnClientDropDownClosed"
                                            DataValueField="aca_cov_id" DataTextField="aca_cvg_typ_code" EmptyMessage="Select"
                                            EnableLoadOnDemand="true" EnableCheckAllItemsCheckBox="true" HighlightTemplatedItems="true"
                                            DataSourceID="sdsAcaCoverages" AppendDataBoundItems="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 20px;">
                                                        </td>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderACACovCode" runat="server" Width="100px" Text="Coverage Code"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 20px;">
                                                            <asp:CheckBox ID="cbACACov" runat="server" />
                                                        </td>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItemACACovCode" runat="server" SkinID="NoBold" Text='<%#Eval("aca_cvg_typ_code")%>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblItemACACovDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                        </td>
                                                        <td style="display: none">
                                                            <asp:Label ID="lblACACovID" runat="server" SkinID="NoBold" Text='<%#Eval("aca_cov_id")%>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SafeHarborCode" FilterControlAltText="Filter SafeHarborCode column"
                                    HeaderText="Safe Harbor Code" SortExpression="SafeHarborCode" UniqueName="SafeHarborCode"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblSafeHarborCode" runat="server" Text='<%# Eval("SafeHarborCode") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbACASafeCode" runat="server" Width="100%" DropDownWidth="500px"
                                            Text='<%# Eval("SafeHarborCode") %>' DataValueField="aca_safe_har_cod_id" DataTextField="safe_harbor_code"
                                            EmptyMessage="Select" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                            TabIndex="3" DataSourceID="sdsAcaSafeHarbors" OnClientDropDownClosed="rcbACASafeCode_OnClientDropDownClosed"
                                            AppendDataBoundItems="true" EnableCheckAllItemsCheckBox="true" OnClientDropDownOpened="rcbACASafeCode_OnClientDropDownOpened">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 20px;">
                                                        </td>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderACASafCode" runat="server" Width="100px" Text="Coverage Code"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblHeaderSafDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 20px;">
                                                            <asp:CheckBox ID="cbSafeHarbor" runat="server" />
                                                        </td>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItemACASafCode" runat="server" SkinID="NoBold" Text='<%#Eval("safe_harbor_code")%>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblItemACASafDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                        </td>
                                                        <td style="display: none">
                                                            <asp:Label ID="lblSafeHarborID" runat="server" SkinID="NoBold" Text='<%#Eval("aca_safe_har_cod_id")%>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="aca_fund_typ_code" HeaderText="ACA Fund Type Code"
                                    UniqueName="aca_fund_typ_code" FilterControlWidth="75%" AutoPostBackOnFilter="true"
                                    SortExpression="aca_fund_typ_code">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbACAFund" runat="server" Width="100%" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("aca_fund_typ_code").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbACAFund_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="FULL-INS" Value="FULL-INS" />
                                                <telerik:RadComboBoxItem Text="SELF-INS" Value="SELF-INS" />
                                                <telerik:RadComboBoxItem Text="ANY" Value="ANY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbACAFund" runat="server">
                                            <script type="text/javascript">
                                                function rcbACAFund_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("aca_fund_typ_code", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("aca_fund_typ_code", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblACAFundTypeCode" runat="server" Text='<%# Eval("aca_fund_typ_code") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbACAFundTypeCode" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                            Width="100%" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                            TabIndex="4" SelectedValue='<%# Eval("aca_fund_typ_code") %>' OnClientKeyPressing="ACALogicRules_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="FULL-INS" Text="FULL-INS" />
                                                <telerik:RadComboBoxItem runat="server" Value="SELF-INS" Text="SELF-INS" />
                                                <telerik:RadComboBoxItem runat="server" Value="ANY" Text="ANY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="employment_status" HeaderText="Employment Status"
                                    UniqueName="employment_status" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                    SortExpression="employment_status">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEmployment" runat="server" Width="100%" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("employment_status").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbEmployment_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="FULL TIME" Value="FULLTIME" />
                                                <telerik:RadComboBoxItem Text="PART TIME" Value="PARTTIME" />
                                                <telerik:RadComboBoxItem Text="VARIABLE" Value="VARIABLE" />
                                                <telerik:RadComboBoxItem Text="NO HOURS" Value="NO-HOURS" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEmployment" runat="server">
                                            <script type="text/javascript">
                                                function rcbEmployment_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("employment_status", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("employment_status", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEmploymentStatus" runat="server" Text='<%# Eval("employment_status") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbEmploymentStatus" runat="server" Filter="StartsWith"
                                            TabIndex="5" SelectedValue='<%# Eval("employment_status") %>' Width="100%" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="FULLTIME" Text="FULL TIME" />
                                                <telerik:RadComboBoxItem runat="server" Value="PARTTIME" Text="PART TIME" />
                                                <telerik:RadComboBoxItem runat="server" Value="VARIABLE" Text="VARIABLE" />
                                                <telerik:RadComboBoxItem runat="server" Value="NO-HOURS" Text="NO HOURS" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="covered_month_flag" UniqueName="covered_month_flag"
                                    SortExpression="covered_month_flag" HeaderText="Covered Month?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCoveredMonth" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("covered_month_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCoveredMonth_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCoveredMonth" runat="server">
                                            <script type="text/javascript">
                                                function rcbCoveredMonth_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("covered_month_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("covered_month_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCoveredMonth" runat="server" Checked='<%# IF(Eval("covered_month_flag") Is DBNull.Value, "False", IF(Eval("covered_month_flag") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCoveredMonth" runat="server" TabIndex="6" Checked='<%# IF(Eval("covered_month_flag") Is DBNull.Value, "False", IF(Eval("covered_month_flag") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="covered_eom_flag" UniqueName="covered_eom_flag"
                                    SortExpression="covered_eom_flag" HeaderText="Covered EOM?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCoveredEOM" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("covered_eom_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCoveredEOM_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCoveredEOM" runat="server">
                                            <script type="text/javascript">
                                                function rcbCoveredEOM_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("covered_eom_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("covered_eom_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCoveredEOM" runat="server" Checked='<%# IF(Eval("covered_eom_flag") Is DBNull.Value, "False", IF(Eval("covered_eom_flag") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCoveredEOM" runat="server" TabIndex="7" Checked='<%# IF(Eval("covered_eom_flag") Is DBNull.Value, "False", IF(Eval("covered_eom_flag") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="waiting_period_flag" UniqueName="waiting_period_flag"
                                    SortExpression="waiting_period_flag" HeaderText="Waiting Period?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbWaitingPeriod" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("waiting_period_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbWaitingPeriod_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbWaitingPeriod" runat="server">
                                            <script type="text/javascript">
                                                function rcbWaitingPeriod_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("waiting_period_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("waiting_period_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbWaitingPeriod" runat="server" Checked='<%# IF(Eval("waiting_period_flag") Is DBNull.Value, "False", IF(Eval("waiting_period_flag") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbWaitingPeriod" runat="server" TabIndex="8" Checked='<%# IF(Eval("waiting_period_flag") Is DBNull.Value, "False", IF(Eval("waiting_period_flag") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cobra_retiree_type" HeaderText="COBRA Retiree Type"
                                    UniqueName="cobra_retiree_type" FilterControlWidth="75%" AutoPostBackOnFilter="true"
                                    SortExpression="cobra_retiree_type">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCOBRAR" runat="server" Width="100%" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("cobra_retiree_type").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbCOBRA_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                <telerik:RadComboBoxItem Text="COBRA" Value="COBRA" />
                                                <telerik:RadComboBoxItem Text="RETIREE" Value="RETIREE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCOBRA" runat="server">
                                            <script type="text/javascript">
                                                function rcbCOBRA_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("cobra_retiree_type", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("cobra_retiree_type", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCOBRARetireeType" runat="server" Text='<%# Eval("cobra_retiree_type") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbCOBRARetireeType" runat="server" Filter="StartsWith"
                                            TabIndex="9" SelectedValue='<%# Eval("cobra_retiree_type") %>' OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            MarkFirstMatch="true" Width="100%" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="NONE" Text="NONE" />
                                                <telerik:RadComboBoxItem runat="server" Value="COBRA" Text="COBRA" />
                                                <telerik:RadComboBoxItem runat="server" Value="RETIREE" Text="RETIREE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="union_flag" UniqueName="union_flag" SortExpression="union_flag"
                                    HeaderText="Union?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbUnion" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("union_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbUnion_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbUnion" runat="server">
                                            <script type="text/javascript">
                                                function rcbUnion_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("union_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("union_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbUnion" runat="server" Checked='<%# IF(Eval("union_flag") Is DBNull.Value, "False", IF(Eval("union_flag") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbUnion" runat="server" TabIndex="10" Checked='<%# IF(Eval("union_flag") Is DBNull.Value, "False", IF(Eval("union_flag") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="admin_error_flag" UniqueName="admin_error_flag"
                                    SortExpression="admin_error_flag" HeaderText="Admin Error?" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbAdminError" Width="100%" runat="server" MarkFirstMatch="true"
                                            OnClientKeyPressing="ACALogicRules_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("admin_error_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbAdminError_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbAdminError" runat="server">
                                            <script type="text/javascript">
                                                function rcbAdminError_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("admin_error_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("admin_error_flag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAdminError" runat="server" Checked='<%# IF(Eval("admin_error_flag") Is DBNull.Value, "False", IF(Eval("admin_error_flag") = "Y", "True", "False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAdminError" runat="server" TabIndex="11" Checked='<%# IF(Eval("admin_error_flag") Is DBNull.Value, "False", IF(Eval("admin_error_flag") = "Y", "True", "False")) %>' />
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="admin_error_text" FilterControlAltText="Filter admin_error_text column"
                                    HeaderText="Admin Error Text" SortExpression="admin_error_text" UniqueName="admin_error_text"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminErrorText" runat="server" Text='<%# Eval("admin_error_text") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAdminErrorText" runat="server" MaxLength="255" Width="100%"
                                            TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Eval("admin_error_text") %>'
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="line_14" HeaderText="Line 14" UniqueName="line_14"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" SortExpression="line_14">
                                    <ItemTemplate>
                                        <asp:Label ID="lblLine14" runat="server" Text='<%# Eval("line_14") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbLine14" runat="server" Width="85%" DropDownWidth="500px"
                                            TabIndex="13" Text='<%# Eval("line_14") %>' DataValueField="aca_cov_id" DataTextField="aca_cvg_typ_code"
                                            EmptyMessage="Select" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                            Filter="StartsWith" DataSourceID="sdsAcaCoverages" MarkFirstMatch="true" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderACACovCode" runat="server" Width="100px" Text="Coverage Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItemACACovCode" runat="server" SkinID="NoBold" Text='<%#Eval("aca_cvg_typ_code")%>'></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblItemACACovDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManLine14" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLine14" runat="server" ControlToValidate="rcbLine14"
                                            ErrorMessage="Please select Line 14" ForeColor="Red" ValidationGroup="vgACALogicRules"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="line_15" HeaderText="Line 15" UniqueName="line_15"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" SortExpression="line_15">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbLine" runat="server" Width="100%" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("line_15").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbLine_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="AMOUNT" Value="AMOUNT" />
                                                <telerik:RadComboBoxItem Text="BLANK" Value="BLANK" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbLine" runat="server">
                                            <script type="text/javascript">
                                                function rcbLine_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("line_15", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("line_15", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLine15" runat="server" Text='<%# Eval("line_15") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbLine15" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                            TabIndex="14" SelectedValue='<%# Eval("line_15") %>' Width="100%" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="AMOUNT" Text="AMOUNT" />
                                                <telerik:RadComboBoxItem runat="server" Value="BLANK" Text="BLANK" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="line_16" HeaderText="Line 16" UniqueName="line_16"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" SortExpression="line_16">
                                    <ItemTemplate>
                                        <asp:Label ID="lblLine16" runat="server" Text='<%# Eval("line_16") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbLine16" runat="server" Width="85%" DropDownWidth="500px"
                                            TabIndex="15" Text='<%# Eval("line_16") %>' DataValueField="aca_safe_har_cod_id"
                                            DataTextField="safe_harbor_code" EmptyMessage="Select" HighlightTemplatedItems="true"
                                            EnableLoadOnDemand="true" Filter="StartsWith" DataSourceID="sdsAcaSafeHarbors"
                                            MarkFirstMatch="true" OnClientKeyPressing="ACALogicRules_OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderACASafCode" runat="server" Width="100px" Text="Coverage Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" align="left" valign="top">
                                                            <asp:Label ID="lblHeaderSafDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItemACASafCode" runat="server" SkinID="NoBold" Text='<%#Eval("safe_harbor_code")%>'></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblItemACASafDesc" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManLine16" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvLine16" runat="server" ControlToValidate="rcbLine16"
                                            ErrorMessage="Please select Line 16" ForeColor="Red" ValidationGroup="vgACALogicRules"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="effective_date" HeaderText="Eff Date" SortExpression="effective_date"
                                    UniqueName="effective_date" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" DbSelectedDate='<%# Eval("effective_date")%>'
                                            Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblManLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                            ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red" ValidationGroup="vgACALogicRules"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("effective_date", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="termination_date" DataType="System.DateTime"
                                    FilterControlAltText="Filter termination_date column" HeaderText="Term Date"
                                    SortExpression="termination_date" UniqueName="termination_date" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" DbSelectedDate='<%# Eval("termination_date")%>'
                                            Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="17" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("termination_date", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Deletecolumn"
                                    ConfirmTextFields="fte_equivalent_type" ConfirmTextFormatString="Are you sure you want to delete the FTE Equivalent Type - {0}?">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsACALogicRules" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                         aca_log_rul_id
                                        , fte_equivalent_type
                                        , aca_fund_typ_code
                                        , employment_status
                                        , covered_month_flag
                                        , covered_eom_flag
                                        , waiting_period_flag
                                        , cobra_retiree_type
                                        , union_flag
                                        , admin_error_flag
                                        , admin_error_text
                                        , line_14
                                        , line_15
                                        , line_16
                                        , effective_date
                                        , termination_date
                                        ,(SELECT  
                                            LISTAGG(ac.aca_cvg_typ_code, ', ') WITHIN GROUP (ORDER BY ac.aca_cvg_typ_code) 
                                        FROM  
                                            aca_cvg_rules ar 
                                            JOIN aca_coverages ac ON (ac.aca_cov_id = ar.aca_cov_id) WHERE aca_log_rul_id =acl.aca_log_rul_id)  CvgCode
                                        ,(SELECT  
                                            LISTAGG(ac.aca_cov_id, ',') WITHIN GROUP (ORDER BY ac.aca_cov_id) 
                                        FROM  
                                            aca_cvg_rules ar 
                                            JOIN aca_coverages ac ON (ac.aca_cov_id = ar.aca_cov_id) WHERE aca_log_rul_id =acl.aca_log_rul_id)  CvgId
                                        ,(SELECT  
                                            LISTAGG(shc.safe_harbor_code, ', ') WITHIN GROUP (ORDER BY shc.safe_harbor_code) 
                                         FROM  aca_safe_harbor_rules ashr JOIN aca_safe_harbor_codes shc ON (shc.aca_safe_har_cod_id = ashr.aca_safe_har_cod_id) WHERE aca_log_rul_id =acl.aca_log_rul_id) SafeHarborCode
                                        ,(SELECT  
                                            LISTAGG(shc.aca_safe_har_cod_id, ',') WITHIN GROUP (ORDER BY shc.aca_safe_har_cod_id) 
                                         FROM  aca_safe_harbor_rules ashr JOIN aca_safe_harbor_codes shc ON (shc.aca_safe_har_cod_id = ashr.aca_safe_har_cod_id) WHERE aca_log_rul_id =acl.aca_log_rul_id) SafeHarborId
                                    FROM
                                        aca_logic_rules acl
                                    ORDER BY
                                        termination_date DESC, effective_date DESC
                              "></asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsAcaSafeHarbors" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                            aca_safe_har_cod_id
	                                        , safe_harbor_code
                                            , description
                                       FROM 
	                                        aca_safe_harbor_codes
                                       WHERE
	                                        display_flag='Y' 
                                       ORDER BY 
                                            safe_harbor_code
                              "></asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsAcaCoverages" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                             aca_cov_id
	                                         , aca_cvg_typ_code
                                             , description
                                       FROM 
	                                        aca_coverages  
                                       WHERE
	                                        display_flag='Y'
                                       ORDER BY            
	                                       aca_cvg_typ_code"></asp:SqlDataSource>
                    <asp:HiddenField ID="hfCovId" runat="server" />
                    <asp:HiddenField ID="hfSafeHarborId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
