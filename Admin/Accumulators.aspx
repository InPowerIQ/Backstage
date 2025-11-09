<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Accumulators.aspx.vb" Inherits="Admin_Accumulators" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAccumulators" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAccumulator" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAccum" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampAccum" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1AccumuTyp">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1AccumuTyp" LoadingPanelID="ralpAccum" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAccumulator" runat="server">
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

                function rgAccumulators_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (200 > dataHeight) {

                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (320 * 0.56) + "px";
                    }
                    if ($find("<%= rgAccumulators.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgAccumulators.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgAccumTyp_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {

                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (320 * 0.67) + "px";
                    }
                }

                function rcbIneComment_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbIneCde", "lblIneComment")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItInComm").innerHTML;
                    }
                }

                function rcbIneComment_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("rcbIneCde", "lblIneComment")).innerHTML = "";
                    }
                }

                function rcbEobComment_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbEobCde", "lblEobComment")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItEobComm").innerHTML;
                    }
                }

                function rcbEobComment_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("rcbEobCde", "lblEobComment")).innerHTML = "";
                    }
                }

                function rcbEobFamComment_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbEobFmCde", "lblEobFmComment")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItEobFmComm").innerHTML;
                    }
                }

                function rcbEobFamComment_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("rcbEobFmCde", "lblEobFmComment")).innerHTML = "";
                    }
                }

                function rcbAccum_OnClientKeyPressing(sender, args) {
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
        <table id="tb1AccumuTyp" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblAcc" runat="server">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAccumTyp" runat="server" Width="620px" CellSpacing="0" DataSourceID="edsAccumTypes"
                                    GridLines="None" AllowSorting="True">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="True"></Selecting>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgAccumTyp_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACC_TYP_ID" DataSourceID="edsAccumTypes"
                                        AllowMultiColumnSorting="True">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="ACC_TYP_CODE" FilterControlAltText="Filter ACC_TYP_CODE column"
                                                HeaderText="Accum Type" SortExpression="ACC_TYP_CODE" UniqueName="ACC_TYP_CODE">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                <ItemStyle VerticalAlign="Top" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" />
                                                <ItemStyle VerticalAlign="Top" Width="400px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                UniqueName="AccumTypeDelete" CommandName="Delete" ConfirmTextFields="ACC_TYP_CODE"
                                                ConfirmTextFormatString="Are you sure you want to delete this Accum Type - {0}?">
                                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" Width="60px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblAccumul" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAccumulators" runat="server" AllowAutomaticDeletes="True"
                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsAccumulators"
                                    GridLines="None" Width="100%" AllowSorting="True" AllowFilteringByColumn="false">
                                    <ValidationSettings ValidationGroup="vgAccum" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                                        <ClientEvents OnGridCreated="rgAccumulators_OnGridCreated" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACC_ID" DataSourceID="edsAccumulators"
                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                        <CommandItemSettings AddNewRecordText="Add Accumulator" />
                                        <CommandItemTemplate>
                                            <table id="tblCommandtemplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Accumulator" CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Accumulator" ForeColor="White"
                                                            CommandName="InitInsert"></asp:LinkButton>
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AccumEdit" InsertText="Save">
                                                <HeaderStyle HorizontalAlign="Center" Width="60px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="ACC_CODE" FilterControlAltText="Filter ACC_CODE column"
                                                FilterControlWidth="80%" HeaderText="Accumulator" SortExpression="ACC_CODE" UniqueName="ACC_CODE"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbAccCode" runat="server" Text='<%# Bind("ACC_CODE") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        MaxLength="10" Width="95%" TabIndex="1">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvAccCde" runat="server" SkinID="clserror" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAccCde" runat="server" ControlToValidate="rtbAccCode"
                                                        ForeColor="Red" ErrorMessage="Please enter Code" ValidationGroup="vgAccum" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAccCode" runat="server" Text='<%# Eval("ACC_CODE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                <ItemStyle VerticalAlign="Top" Width="200px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbAccDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        Style="text-transform: uppercase" MaxLength="60" Width="95%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvAccDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAccDesc" runat="server" ControlToValidate="rtbAccDesc"
                                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgAccum"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAccDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" Width="250px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CONSIDER_ALL_PAID_AMOUNTS" FilterControlAltText="Filter CONSIDER_ALL_PAID_AMOUNTS column"
                                                HeaderText="Consider All Paid Amounts?" SortExpression="CONSIDER_ALL_PAID_AMOUNTS"
                                                FilterControlWidth="80%" UniqueName="CONSIDER_ALL_PAID_AMOUNTS" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaidAmounts" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CONSIDER_ALL_PAID_AMOUNTS").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPaidAmounts_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbAccum_OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPrimaryPatientResp" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaidAmounts_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("CONSIDER_ALL_PAID_AMOUNTS", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("CONSIDER_ALL_PAID_AMOUNTS", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbCnsAllPaidAmt" runat="server" Checked='<%# IIF(Eval("CONSIDER_ALL_PAID_AMOUNTS")="Y","True","False") %>'
                                                        TabIndex="3" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbCnsAllPaidAmt" runat="server" TabIndex="3" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbCnsAllPaidAmt" runat="server" Checked='<%# IIF(Eval("CONSIDER_ALL_PAID_AMOUNTS")="Y","TRUE","FALSE") %>'
                                                        Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Inel Code" SortExpression="INELIGIBLE_CODES.INE_CODE"
                                                DataField="INELIGIBLE_CODES.INE_CODE" UniqueName="INELIGIBLE_CODES.INE_CODE"
                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" FilterControlAltText="INELIGIBLE_CODES.INE_CODE"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbIneCde" runat="server" SelectedValue='<%# Bind("INE_ID") %>'
                                                        OnClientSelectedIndexChanged="rcbIneComment_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbIneComment_OnClientDropDownClosed"
                                                        DropDownWidth="550px" DataSourceID="edsIneligibleCodes" DataTextField="INE_CODE"
                                                        DataValueField="INE_ID" EmptyMessage="Select" Width="100px" HighlightTemplatedItems="true"
                                                        MarkFirstMatch="true" TabIndex="4" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="rcbAccum_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table width="550px">
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblInCde" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblInComm" runat="server" Text="Comments"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblItInCde" runat="server" SkinID="NoBold" Text='<%# Eval("INE_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblItInComm" runat="server" SkinID="NoBold" Text='<%# Eval("INE_COMMENT") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblIneCde" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                <ItemStyle VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Inel Comment" DataField="INELIGIBLE_CODES.INE_COMMENT"
                                                FilterControlAltText="INELIGIBLE_CODES.INE_COMMENT" SortExpression="INELIGIBLE_CODES.INE_COMMENT"
                                                FilterControlWidth="80%" UniqueName="INELIGIBLE_CODES.INE_COMMENT" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblIneComment" runat="server" SkinID="NoBold" Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'
                                                        TabIndex="5"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblIneComment" runat="server" SkinID="NoBold" TabIndex="5"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblInComment" runat="server" SkinID="NoBold" Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" Width="400px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Indiv EOB" DataField="EOB_COMMENTS.EOB_CODE"
                                                SortExpression="EOB_COMMENTS.EOB_CODE" UniqueName="EOB_COMMENTS.EOB_CODE" FilterControlWidth="80%"
                                                FilterControlAltText="EOB_COMMENTS.EOB_CODE" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbEobCde" runat="server" SelectedValue='<%# Bind("EOB_ID_FOR_INDIV") %>'
                                                        OnClientSelectedIndexChanged="rcbEobComment_OnClientSelectedIndexChanged" DropDownWidth="550px"
                                                        DataSourceID="edsEobCom" DataTextField="EOB_CODE" DataValueField="EOB_ID" EmptyMessage="Select"
                                                        Width="100px" HighlightTemplatedItems="true" MarkFirstMatch="true" TabIndex="6"
                                                        OnClientDropDownClosed="rcbEobComment_OnClientDropDownClosed" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbAccum_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table width="550px">
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEobCde" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEobComm" runat="server" Text="Comments"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblItEobCde" runat="server" SkinID="NoBold" Text='<%# Eval("EOB_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblItEobComm" runat="server" SkinID="NoBold" Text='<%# Eval("EOB_COMMENT") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblIndivEobCde" runat="server" Text='<%# Eval("EOB_COMMENTS.EOB_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                <ItemStyle VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Indiv EOB Comment" SortExpression="EOB_COMMENTS.EOB_COMMENT"
                                                FilterControlWidth="80%" DataField="EOB_COMMENTS.EOB_COMMENT" UniqueName="EOB_COMMENTS.EOB_COMMENT"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="EOB_COMMENTS.EOB_COMMENT">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEobComment" runat="server" SkinID="NoBold" Text='<%#Eval("EOB_COMMENTS.EOB_COMMENT")%>'
                                                        TabIndex="7"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblEobComment" runat="server" SkinID="NoBold" TabIndex="7"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblIndivEobComment" runat="server" SkinID="NoBold" Text='<%#Eval("EOB_COMMENTS.EOB_COMMENT")%>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" Width="400px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Family EOB" SortExpression="EOB_COMMENTS1.EOB_CODE"
                                                UniqueName="EOB_COMMENTS1.EOB_CODE" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                DataField="EOB_COMMENTS1.EOB_CODE" FilterControlAltText="EOB_COMMENTS1.EOB_CODE"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbEobFmCde" runat="server" SelectedValue='<%# Bind("EOB_ID_FOR_FAMILY") %>'
                                                        OnClientSelectedIndexChanged="rcbEobFamComment_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbEobFamComment_OnClientDropDownClosed" DropDownWidth="550px"
                                                        DataSourceID="edsEobCom" DataTextField="EOB_CODE" DataValueField="EOB_ID" EmptyMessage="Select"
                                                        Width="100px" HighlightTemplatedItems="true" MarkFirstMatch="true" TabIndex="8"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbAccum_OnClientKeyPressing">
                                                        <HeaderTemplate>
                                                            <table width="550px">
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEobFmCde" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblEobFmComm" runat="server" Text="Comments"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblItEobFmCde" runat="server" SkinID="NoBold" Text='<%# Eval("EOB_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblItEobFmComm" runat="server" SkinID="NoBold" Text='<%# Eval("EOB_COMMENT") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblIndivEobFmCde" runat="server" Text='<%# Eval("EOB_COMMENTS1.EOB_CODE") %>'
                                                        SkinID="NoBold"> </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                <ItemStyle VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Family EOB Comment" SortExpression="EOB_COMMENTS1.EOB_COMMENT"
                                                DataField="EOB_COMMENTS1.EOB_COMMENT" FilterControlAltText="EOB_COMMENTS1.EOB_COMMENT"
                                                FilterControlWidth="80%" UniqueName="EOB_COMMENTS1.EOB_COMMENT" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEobFmComment" runat="server" Text='<%#Eval("EOB_COMMENTS1.EOB_COMMENT")%>'
                                                        SkinID="NoBold" TabIndex="9"></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblEobFmComment" runat="server" SkinID="NoBold" TabIndex="9"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblIndivEobFmComment" runat="server" SkinID="NoBold" Text='<%#Eval("EOB_COMMENTS1.EOB_COMMENT")%>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="400px" Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" Width="400px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                UniqueName="AccumDelete" CommandName="Delete" ConfirmTextFields="ACC_CODE" ConfirmTextFormatString="Are you sure you want to delete this Accumulator - {0}?">
                                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" Width="60px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsAccumulators" runat="server" DefaultContainerName="ClaimCodesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="ACCUMULATORS" OrderBy="it.ACC_CODE" Include="INELIGIBLE_CODES,EOB_COMMENTS,EOB_COMMENTS1">
                                    <InsertParameters>
                                        <asp:Parameter Name="CONSIDER_ALL_PAID_AMOUNTS" DbType="String" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="CONSIDER_ALL_PAID_AMOUNTS" DbType="String" />
                                    </UpdateParameters>
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgAccumTyp" DbType="Int32" Name="ACC_TYP_ID" PropertyName="SelectedValue" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsIneligibleCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="INELIGIBLE_CODES" OrderBy="it.INE_CODE">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsEobCom" runat="server" DefaultContainerName="ClaimCodesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="EOB_COMMENTS" OrderBy="it.EOB_CODE">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsAccumTypes" runat="server" DefaultContainerName="ClaimCodesEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="ACCUMULATOR_TYPES" OrderBy="it.ACC_TYP_CODE">
                                </asp:EntityDataSource>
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
