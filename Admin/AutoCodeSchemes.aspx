<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AutoCodeSchemes.aspx.vb"
    Inherits="Admin_AutocodeSchemes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAutoCodeSchemes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAutoCodeSchemes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAutoCodeSchemes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAutoCodeSchemes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAutoCodeSchemes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAutoCodeSchemes" LoadingPanelID="ralpAutoCodeSchemes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAutoCodeSchemes" runat="server">
            <script type="text/javascript" language="javascript">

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

                var RangeRuleRowClick = "Y"
                var RangeRuleSelectIndex
                var RuleSchmeRowFlag = "Y"
                var RuleSchmeRowIndex
                var RangeRowIndex
                var RangeFlag = "Y"
                var RangeBenCodeRowClick = "Y"
                var RangeBenCodeSelectIndex

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgRuleSchemes") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        if ($find("<%= rgRuleSchemes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgRuleSchemes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgBenfitsBenfitCode") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                        if ($find("<%= rgBenfitsBenfitCode.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgBenfitsBenfitCode.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgRangeBenefitCodes") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                        if ($find("<%= rgRangeBenefitCodes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgRangeBenefitCodes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgBenefitsRules") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                    }

                    if (sender.get_id() == "rgRange") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                        if ($find("<%= rgRange.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgRange.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgRangeRules") {
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                        if ($find("<%= rgRangeRules.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgRangeRules.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rtsAutoCodes_OnClientTabSelected(sender, args) {
                    if (sender.findTabByText("Benefits").get_selected()) {
                        GridCreated($find("<%= rgBenfitsBenfitCode.ClientID %>"), '');
                    }
                    if (sender.findTabByText("Benefits").get_selected()) {
                        GridCreated($find("<%= rgBenefitsRules.ClientID %>"), '');
                    }
                    if (sender.findTabByText("Range").get_selected()) {
                        GridCreated($find("<%= rgRange.ClientID %>"), '');
                    }
                    if (sender.findTabByText("Range").get_selected()) {
                        GridCreated($find("<%= rgRangeRules.ClientID %>"), '');
                    }
                    if (sender.findTabByText("Range").get_selected()) {
                        GridCreated($find("<%= rgRangeBenefitCodes.ClientID %>"), '');
                    }
                }

                function rcbBenCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_text() != "") {
                        var senderID = sender.get_element().id;
                        var lblCbBenDescription = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                        document.getElementById(senderID.replace("rcbBenCode", "lblBenDescription")).innerHTML = lblCbBenDescription;
                    }
                }

                function rcbBenCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("rcbBenCode", "lblBenDescription")).innerHTML = "";
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RuleSchmeInsert_OnClientClick(sender, args) {
                    if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }

                }

                function rgRuleSchemes_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "RebindGrid") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRuleScheme")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgRuleSchemes_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        RuleSchmeRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }

                }

                function rgRuleSchemes_OnRowSelecting(sender, args) {
                    if (RuleSchmeRowFlag == "Y") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            RuleSchmeRowFlag = "N";
                            sender.get_masterTableView().get_dataItems()[RuleSchmeRowIndex].set_selected(true);
                            RuleSchmeRowFlag = "Y"
                        }
                    }
                }

                function InserBenefitCodes_OnClientClick(sender, args) {
                    if ($find("<%= rgRangeRules.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Range Rules before adding Benefit Code.");
                        return false;
                    }
                    if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }

                function RangeRules_OnClientClick(sender, args) {
                    if ($find("<%= rgRuleSchemes.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Rule Schemes before adding Range Rules.");
                        return false;
                    }
                    if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }

                function rgRangeRules_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "RebindGrid") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRuleRanges")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgRangeBenefitCodes_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "RebindGrid") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgBenCodes")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgRangeBenefitCodes_OnRowSelecting(sender, args) {
                    if (RangeBenCodeRowClick == "Y") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            RangeBenCodeRowClick = "N";
                            sender.get_masterTableView().get_dataItems()[RangeBenCodeSelectIndex].set_selected(true);
                            RangeBenCodeRowClick = "Y"
                        }
                    }
                }

                function rgRangeBenefitCodes_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        RangeBenCodeSelectIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgRangeRules_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        RangeRuleSelectIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgRangeRules_OnRowSelecting(sender, args) {
                    if (RangeRuleRowClick == "Y") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            RangeRuleRowClick = "N";
                            sender.get_masterTableView().get_dataItems()[RangeRuleSelectIndex].set_selected(true);
                            RangeRuleRowClick = "Y"
                        }
                    }
                }

                function rgRange_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        RangeRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgRange_OnRowSelecting(sender, args) {
                    if (RangeFlag == "Y") {
                        if ((document.getElementById("<%= hfRangeRuleEdit.clientID %>").value == "YES") || (document.getElementById("<%= hfRangeBenEdit.clientID %>").value == "YES")) {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            RangeFlag = "N";
                            sender.get_masterTableView().get_dataItems()[RangeRowIndex].set_selected(true);
                            RangeFlag = "Y"
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAutoCodeSchemes" runat="server" style="table-layout: fixed" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRuleSchemes" runat="server" CellSpacing="0" DataSourceID="edsRuleSchemes"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="100%" AllowSorting="true" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgRuleScheme" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnRowClick="rgRuleSchemes_OnRowClick" OnRowSelecting="rgRuleSchemes_OnRowSelecting"
                                OnCommand="rgRuleSchemes_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BEN_SCH_ID"
                            DataSourceID="edsRuleSchemes" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Rule Schemes" />
                            <CommandItemTemplate>
                                <table id="tblRuleSchmeCmdItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 1%">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Rule Scheme" CommandName="InitInsert" OnClientClick="return RuleSchmeInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap; width: 5%;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return RuleSchmeInsert_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Rule Scheme" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="87%">
                                            <asp:LinkButton ID="lnkRuleSchemeClearFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 80%; white-space: nowrap">
                                            <asp:LinkButton ID="lnkRuleSchmeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="5%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="BEN_SCH_CODE" FilterControlAltText="Filter BEN_SCH_CODE column"
                                    HeaderText="Scheme" SortExpression="BEN_SCH_CODE" UniqueName="BEN_SCH_CODE" FilterControlWidth="75%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSchemeCode" runat="server" Text='<%# Bind("BEN_SCH_CODE") %>'
                                            TabIndex="1" Width="92%" MaxLength="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblRuleScheme" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSchemeCode" runat="server" ControlToValidate="rtbSchemeCode"
                                            ErrorMessage="Please enter Scheme" ForeColor="Red" ValidationGroup="vgRuleScheme"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSchemeCode" runat="server" Text='<%# Eval("BEN_SCH_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    AndCurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRsDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="96%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblRsDescimportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRsDescription" runat="server" ControlToValidate="rtbRsDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgRuleScheme"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRsDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="34%" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="34%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Effective Date"
                                    SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Culture="en-US" MinDate="01/01/1900"
                                            MaxDate="01/01/3000" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                            <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="3" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblEffDateimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                            ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgRuleScheme"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Termination Date"
                                    SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                            DbSelectedDate='<%# Bind("TERMINATION_DATE")%>' MaxDate="3000-01-01" Width="100px">
                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffDate"
                                            ForeColor="Red" ControlToValidate="rdpTermDate" Display="Dynamic" ErrorMessage="&lt;br/&gt;Effective Date Should be&lt;br/&gt;greater than Termination Date "
                                            Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgRuleScheme">
                                        </asp:CompareValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                    HeaderText="Comment" SortExpression="COMMENTS" UniqueName="COMMENTS" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbComments" runat="server" Text='<%# Bind("COMMENTS") %>'
                                            TabIndex="5" TextMode="MultiLine" MaxLength="4000" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblComments" runat="server" Text='<%# Eval("COMMENTS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="BEN_SCH_CODE" ConfirmTextFormatString="Are You sure you want to delete the Rule Scheme - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsRuleSchemes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="BENEFIT_RULE_SCHEMES"  OrderBy="it.BEN_SCH_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsAutoCodes" runat="server" MultiPageID="rmpAutoCodes"
                        SelectedIndex="0" OnClientTabSelected="rtsAutoCodes_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Benefits" runat="server" PageViewID="rpvBenefits" Selected="True">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Range" runat="server" PageViewID="rpvRange">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpAutoCodes" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvBenefits" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBenfitsBenfitCode" runat="server" CellSpacing="0" DataSourceID="edsBenfitsBenefitCodes"
                                            GridLines="None" Width="600px" AllowSorting="True" AllowFilteringByColumn="false">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <ClientEvents OnGridCreated="GridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="BEN_ID" DataSourceID="edsBenfitsBenefitCodes"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <CommandItemTemplate>
                                                    <table id="tblBenefitCodeCmdItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td align="right" width="89%">
                                                                <asp:LinkButton ID="lnkBenCodeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="width: 80%; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkBenCodeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="BEN_CODE" DataType="System.String" FilterControlAltText="Filter BEN_CODE column"
                                                        HeaderText="Benefit Code" SortExpression="BEN_CODE" UniqueName="BEN_CODE" FilterControlWidth="80%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="DESCRIPTION" DataType="System.String" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="450px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="450px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsBenfitsBenefitCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="BENEFIT_CODES" EntityTypeFilter="" Select="" OrderBy="it.BEN_CODE">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBenefitsRules" runat="server" CellSpacing="0" DataSourceID="edsBenefitsRules"
                                            GridLines="None" AllowSorting="True" Width="600px" AllowFilteringByColumn="false">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="GridCreated" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="BEN_RUL_COD_ID" DataSourceID="edsBenefitsRules"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table id="tblBenRuleCmdItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td align="left" width="5%">
                                                                <asp:Label ID="lblCmdBenRule" runat="server" Text="Rules"></asp:Label>
                                                            </td>
                                                            <td align="right" width="83%">
                                                                <asp:LinkButton ID="lnkBenRuleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="width: 80%; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkBeruleShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION"
                                                        DataType="System.String" FilterControlAltText="Filter BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION column"
                                                        HeaderText="Type" SortExpression="BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION"
                                                        UniqueName="BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION" FilterControlWidth="80%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="200px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BENEFIT_RULES.RANGE_FROM" DataType="System.String"
                                                        FilterControlAltText="Filter BENEFIT_RULES.RANGE_FROM column" HeaderText="Range From"
                                                        SortExpression="BENEFIT_RULES.RANGE_FROM" UniqueName="BENEFIT_RULES.RANGE_FROM"
                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="BENEFIT_RULES.RANGE_TO" DataType="System.String"
                                                        FilterControlAltText="Filter BENEFIT_RULES.RANGE_TO column" HeaderText="Range To"
                                                        SortExpression="BENEFIT_RULES.RANGE_TO" UniqueName="BENEFIT_RULES.RANGE_TO" FilterControlWidth="80%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsBenefitsRules" runat="server" DefaultContainerName="ClaimCodesEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="BENEFIT_RULE_CODES" Include="BENEFIT_RULES,BENEFIT_CODES,BENEFIT_RULES.BENEFIT_RULE_TYPES"
                                            OrderBy="it.BENEFIT_RULES.BENEFIT_RULE_TYPES.BEN_RUL_TYP_CODE,it.BENEFIT_RULES.RANGE_FROM,it.BENEFIT_RULES.RANGE_FROM">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvRange" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgRange" runat="server" CellSpacing="0" DataSourceID="edsRange"
                                            GridLines="None" Width="600px" AllowSorting="True" AllowFilteringByColumn="false">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <ClientEvents OnGridCreated="GridCreated" OnRowClick="rgRange_OnRowClick" OnRowSelecting="rgRange_OnRowSelecting" />
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="BEN_RUL_TYP_ID" DataSourceID="edsRange"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table id="tblRangeCmdItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td align="right" width="89%">
                                                                <asp:LinkButton ID="lnkRangeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="width: 80%; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkRangeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="BEN_RUL_TYP_CODE" FilterControlAltText="Filter BEN_RUL_TYP_CODE column"
                                                        HeaderText="Range Type" SortExpression="BEN_RUL_TYP_CODE" UniqueName="BEN_RUL_TYP_CODE"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRangeType" runat="server" Text='<%# Bind("BEN_RUL_TYP_CODE") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRangeType" runat="server" Text='<%# Eval("BEN_RUL_TYP_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                MaxLength="60" Style="text-transform: uppercase">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="400px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsRange" runat="server" DefaultContainerName="ClaimCodesEntities"
                                            EnableFlattening="False" EntitySetName="BENEFIT_RULE_TYPES" OrderBy="it.BEN_RUL_TYP_CODE">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadGrid ID="rgRangeRules" runat="server" CellSpacing="0" DataSourceID="edsRangeRules"
                                                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                        AllowSorting="True" Width="420px" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgRuleRanges" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <ClientEvents OnGridCreated="GridCreated" OnRowClick="rgRangeRules_OnRowClick" OnRowSelecting="rgRangeRules_OnRowSelecting"
                                                                OnCommand="rgRangeRules_OnCommand" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BEN_RUL_ID,BEN_SCH_ID"
                                                            AllowMultiColumnSorting="true" DataSourceID="edsRangeRules" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Range Rules" />
                                                            <CommandItemTemplate>
                                                                <table id="tblRangeRulesCmdItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Range Rule" CommandName="InitInsert" OnClientClick="return RangeRules_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Range Rule"
                                                                                SkinID="NoBold" OnClientClick="return RangeRules_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="67%">
                                                                            <asp:LinkButton ID="lnkRangeRulesClearFilter" runat="server" Text="Clear Filter"
                                                                                CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="width: 80%; white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkRangeRulesShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="5%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="RANGE_FROM" FilterControlAltText="Filter RANGE_FROM column"
                                                                    HeaderText="Range From" SortExpression="RANGE_FROM" UniqueName="RANGE_FROM" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRangeFrom" runat="server" Text='<%# Bind("RANGE_FROM") %>'
                                                                            TabIndex="1" Width="85%" MaxLength="20" Style="text-transform: uppercase">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblRangeImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRuleRangeFrom" runat="server" ControlToValidate="rtbRangeFrom"
                                                                            ErrorMessage="Please enter Range From" ForeColor="Red" ValidationGroup="vgRuleRanges"
                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRangeRangeFrom" runat="server" SkinID="NoBold" Text='<%# Eval("RANGE_FROM") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="RANGE_TO" FilterControlAltText="Filter RANGE_TO column"
                                                                    HeaderText="Range To" SortExpression="RANGE_TO" UniqueName="RANGE_TO" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRangeTo" runat="server" Text='<%# Bind("RANGE_TO") %>'
                                                                            TabIndex="2" Width="85%" MaxLength="20" Style="text-transform: uppercase">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblRangetoimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRuleRangeTo" runat="server" ControlToValidate="rtbRangeTo"
                                                                            Display="Dynamic" ErrorMessage="Please enter Range To" ForeColor="Red" ValidationGroup="vgRuleRanges"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRangeRangeTo" runat="server" SkinID="NoBold" Text='<%# Eval("RANGE_TO") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="RANGE_FROM" ConfirmTextFormatString="Are you sure you want to delete this Range Rule - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsRangeRules" runat="server" DefaultContainerName="ClaimCodesEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="BENEFIT_RULES" OrderBy="it.RANGE_FROM,it.RANGE_TO">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgRange" DbType="Int32" Name="BEN_RUL_TYP_ID" PropertyName="SelectedValue" />
                                                            <asp:ControlParameter ControlID="rgRuleSchemes" DbType="Int32" Name="BEN_SCH_ID"
                                                                PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadGrid ID="rgRangeBenefitCodes" runat="server" DataSourceID="edsRangeBenfitcodeCodes"
                                                        CellSpacing="0" GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="true"
                                                        Width="520px" AllowCustomPaging="true">
                                                        <ValidationSettings ValidationGroup="vgBenCodes" />
                                                        <ClientSettings>
                                                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgRangeBenefitCodes_OnCommand"
                                                                OnRowSelecting="rgRangeBenefitCodes_OnRowSelecting" OnRowClick="rgRangeBenefitCodes_OnRowClick" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BEN_RUL_COD_ID"
                                                            DataSourceID="edsRangeBenfitcodeCodes" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Benefit Codes" />
                                                            <CommandItemTemplate>
                                                                <table id="tblRangeBenCodeCmdItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Benefit Code" CommandName="InitInsert" OnClientClick="return InserBenefitCodes_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Benefit Code"
                                                                                SkinID="NoBold" OnClientClick="return InserBenefitCodes_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="71%">
                                                                            <asp:LinkButton ID="lnkRangeBenCodeClearFilter" runat="server" Text="Clear Filter"
                                                                                CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="width: 80%; white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkRangeBenCodeShowFilter" runat="server" Text="Show Filter"
                                                                                CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="5%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="BENEFIT_CODES.BEN_CODE" DataType="System.string"
                                                                    FilterControlAltText="Filter BENEFIT_CODES.BEN_CODE column" HeaderText="Benefit Code"
                                                                    SortExpression="BENEFIT_CODES.BEN_CODE" UniqueName="BENEFIT_CODES.BEN_CODE" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbBenCode" runat="server" DataSourceID="edsBenCode" DataTextField="BEN_CODE"
                                                                            DataValueField="BEN_ID" EmptyMessage="select" SelectedValue='<%# Bind("BEN_ID") %>'
                                                                            ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" Width="90%"
                                                                            DropDownWidth="350px" MarkFirstMatch="true" Filter="StartsWith" AllowCustomText="true"
                                                                            OnClientKeyPressing="OnClientKeyPressing" TabIndex="1" HighlightTemplatedItems="true"
                                                                            Height="300px" OnClientSelectedIndexChanged="rcbBenCode_OnClientSelectedIndexChanged"
                                                                            OnClientDropDownClosed="rcbBenCode_OnClientDropDownClosed">
                                                                            <HeaderTemplate>
                                                                                <table width="350px">
                                                                                    <tr>
                                                                                        <td align="left" width="130px">
                                                                                            <asp:Label ID="lblCodeHdr" runat="server" Text="Benefit Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" width="220px">
                                                                                            <asp:Label ID="lblDesctHdr" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ItemTemplate>
                                                                                <table width="300px">
                                                                                    <tr>
                                                                                        <td align="left" width="130px">
                                                                                            <asp:Label ID="lblcbBenCode" runat="server" Text='<%# Eval("BEN_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" width="220px">
                                                                                            <asp:Label ID="lblCbBenDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                                SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ItemTemplate>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblBencodeImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvBenCode" runat="server" ErrorMessage="Please select Benefit Code"
                                                                            Display="Dynamic" ControlToValidate="rcbBenCode" ForeColor="Red" ValidationGroup="vgBenCodes"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRangeBenCode" runat="server" Text='<%# Eval("BENEFIT_CODES.BEN_CODE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="BENEFIT_CODES.DESCRIPTION" DataType="System.string"
                                                                    FilterControlAltText="Filter BENEFIT_CODES.DESCRIPTION column" HeaderText="Description"
                                                                    SortExpression="BENEFIT_CODES.DESCRIPTION" UniqueName="BENEFIT_CODES.DESCRIPTION"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblBenDescription" runat="server" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblBenDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblBenDescription" runat="server" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px"
                                                                        Wrap="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                                    UniqueName="DeleteCommandColumn" ConfirmTextFields="BENEFIT_CODES.BEN_CODE" ConfirmTextFormatString="Are you sure you want to delete this Benefit Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsRangeBenfitcodeCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="BENEFIT_RULE_CODES" Include="BENEFIT_CODES,BENEFIT_RULES" OrderBy="it.BENEFIT_CODES.BEN_CODE">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgRangeRules" Name="BEN_RUL_ID" DbType="Int32" PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                    <asp:EntityDataSource ID="edsBenCode" runat="server" DefaultContainerName="ClaimCodesEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="BENEFIT_CODES" OrderBy="it.BEN_CODE">
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:HiddenField ID="hfRangeBenEdit" runat="server" />
                                        <asp:HiddenField ID="hfRangeRuleEdit" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
