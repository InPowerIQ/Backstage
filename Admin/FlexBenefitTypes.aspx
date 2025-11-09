<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexBenefitTypes.aspx.vb"
    Inherits="Admin_FlexBenefitTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>
</head>
<body>
    <form id="fmFlexBenefitTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFlexBenefitTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexBenefitTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramFlexBenefitTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFlexBenefitTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFlexBenefitTypes" LoadingPanelID="ralpFlexBenefitTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbFlexbenefitTypes" runat="server">
            <script type="text/javascript" language="javascript">
                var FlexBenTypeSelect = "Y"
                var FlexBenSelctIndex

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rcbBenCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                    var rcbBenCode = sender.get_id();
                    var senderID = sender.get_element().id;
                    var lblBenDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML
                    document.getElementById(senderID.replace("rcbBenCode", "lblEditBenDesc")).innerHTML = lblBenDesc;
                }

                function BenefitCodeInsert_OnClientClick(sender, args) {
                    if ($find("<%=rgFlexBenefitTypes.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Flex Benefit Types before adding Benefit Code ");
                        return false;
                    }
                }

                function OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgFlexBenefitTypes") {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "150px";
                        }
                        if ($find("<%= rgFlexBenefitTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgFlexBenefitTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgBenefitCode") {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "150px";
                        }
                        if ($find("<%= rgBenefitCode.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgBenefitCode.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                }

                function rgFlexBenefitTypes_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        FlexBenSelctIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgFlexBenefitTypes_OnRowSelecting(sender, args) {
                    if (FlexBenTypeSelect == "Y") {
                        if (document.getElementById("<%= hfFlxBenEdit.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            FlexBenTypeSelect = "N";
                            sender.get_masterTableView().get_dataItems()[FlexBenSelctIndex].set_selected(true);
                            FlexBenTypeSelect = "Y"
                        }
                    }
                }

                function rgFlexBenefitTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfFlxBenEdit.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgObjectType")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }
                function FlxBenTypInsert_OnClientClick(sender) {
                    if (document.getElementById("<%= hfFlxBenEdit.clientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
                function rcbIneligibleCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbBenCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFlexBenefitTypes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFlexBenefitTypes" runat="server" CellSpacing="0" DataSourceID="edsFlexBenefitTypes"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" Width="70%" AllowSorting="true">
                        <ValidationSettings ValidationGroup="vgFlexBenefit" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="OnGridCreated" OnRowClick="rgFlexBenefitTypes_OnRowClick"
                                OnCommand="rgFlexBenefitTypes_OnCommand" OnRowSelecting="rgFlexBenefitTypes_OnRowSelecting" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="FLX_BEN_ID"
                            DataSourceID="edsFlexBenefitTypes" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Flex Benefit Types" />
                            <CommandItemTemplate>
                                <table id="tblFlxCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Flex Benefit Types" CommandName="InitInsert" OnClientClick="return FlxBenTypInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" OnClientClick="return FlxBenTypInsert_OnClientClick(this);"
                                                CommandName="InitInsert" runat="server" Text="Add Flex Benefit Types" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkFlxBenClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkFlxBenShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FLX_BEN_TYPE" FilterControlAltText="Filter FLX_BEN_TYPE column"
                                    HeaderText="Benefit Type" SortExpression="FLX_BEN_TYPE" UniqueName="FLX_BEN_TYPE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditBenefitType" runat="server" Text='<%#Bind("FLX_BEN_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbBenefitType" runat="server" Text='<%# Bind("FLX_BEN_TYPE") %>'
                                            TabIndex="1" Width="90%" MaxLength="10" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblBentypeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBenefitType" runat="server" ControlToValidate="rtbBenefitType"
                                            ErrorMessage="Please enter Benefit Type" ForeColor="Red" ValidationGroup="vgFlexBenefit"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBenefitType" runat="server" Text='<%# Eval("FLX_BEN_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_CODE" DataType="System.string"
                                    FilterControlAltText="Filter INELIGIBLE_CODES.INE_CODE column" HeaderText="Ineligible Code"
                                    SortExpression="INELIGIBLE_CODES.INE_CODE" UniqueName="INELIGIBLE_CODES.INE_CODE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblInsIneligibleCode" runat="server" Text='<%#Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbIneligibleCode" runat="server" DataSourceID="edsIneligibleCode"
                                            DataTextField="INE_CODE" DataValueField="INE_ID" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            AppendDataBoundItems="true" Width="160px" DropDownWidth="500px" EmptyMessage="select"
                                            Height="350px" AllowCustomText="true" SelectedValue='<%# Bind("INE_ID") %>' TabIndex="2"
                                             Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbIneligibleCode_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table width="460px">
                                                    <tr>
                                                        <td align="left" width="80px">
                                                            <asp:Label ID="lblIngCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" width="380px">
                                                            <asp:Label ID="lblCommentHdr" runat="server" Text="Comment"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="460px">
                                                    <tr>
                                                        <td align="left" width="80px">
                                                            <asp:Label ID="lblIngCode" runat="server" Text='<%# Eval("INE_CODE") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" width="380px">
                                                            <asp:Label ID="lblIngComment" runat="server" Text='<%# Eval("INE_COMMENT") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblIngImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvIneligibleCode" runat="server" ControlToValidate="rcbIneligibleCode"
                                            ErrorMessage="Please select Ineligible Code" ForeColor="Red" ValidationGroup="vgFlexBenefit"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIngCode" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFlexDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="3" Width="97%" MaxLength="60" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescImport" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbFlexDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgFlexBenefit"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFlexDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsFlexBenefitTypes" runat="server" ConnectionString="name=AdminFlexEntities"
                        DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_BENEFIT_TYPES" Include="INELIGIBLE_CODES"
                        OrderBy="it.FLX_BEN_TYPE">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsIneligibleCode" runat="server" ConnectionString="name=AdminFlexEntities"
                        DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="INELIGIBLE_CODES" OrderBy="it.INE_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBenefitCode" runat="server" CellSpacing="0" DataSourceID="edsFlextypeBenCode"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="70%" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgBenefitCode" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="FLX_TYP_BEN_ID"
                            DataSourceID="edsFlextypeBenCode" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Benefit Codes" />
                            <CommandItemTemplate>
                                <table id="tblBenCmditem" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Flex Benefit Types" CommandName="InitInsert" OnClientClick="return BenefitCodeInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Flex Benefit Types"
                                                SkinID="NoBold" OnClientClick="return BenefitCodeInsert_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkBenCodeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkBenCodeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="BENEFIT_CODES.BEN_CODE" DataType="System.string"
                                    FilterControlAltText="Filter BENEFIT_CODES.BEN_CODE column" HeaderText="Benfit Code"
                                    SortExpression="BENEFIT_CODES.BEN_CODE" UniqueName="BENEFIT_CODES.BEN_CODE" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbBenCode" runat="server" DataSourceID="edsBenCode" DataTextField="BEN_CODE"
                                            DataValueField="BEN_ID" EmptyMessage="select" SelectedValue='<%# Bind("BEN_ID") %>'
                                            AppendDataBoundItems="true" Width="170px" DropDownWidth="350px" TabIndex="1"
                                            MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true" Height="250px"
                                            OnClientSelectedIndexChanged="rcbBenCode_OnClientSelectedIndexChanged" Filter="StartsWith"
                                             ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbBenCode_OnClientKeyPressing">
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
                                                            <asp:Label ID="lblBenCode" runat="server" Text='<%# Eval("BEN_CODE") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" width="220px">
                                                            <asp:Label ID="lblBenDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblBenCodeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBenCode" runat="server" ControlToValidate="rcbBenCode"
                                            ErrorMessage="Please select Benefit Code" ForeColor="Red" ValidationGroup="vgBenefitCode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBenefitCode" runat="server" Text='<%# Eval("BENEFIT_CODES.BEN_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter BENEFIT_CODES.DESCRIPTION column"
                                    DataField="BENEFIT_CODES.DESCRIPTION" HeaderText="Description" SortExpression="BENEFIT_CODES.DESCRIPTION"
                                    UniqueName="Description" DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditBenDesc" runat="server" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEditBenDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBenDescription" runat="server" Text='<%# Eval("BENEFIT_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="BENEFIT_CODES.BEN_CODE" ConfirmTextFormatString="Are you sure want to delete the Benefit Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsFlextypeBenCode" runat="server" ConnectionString="name=AdminFlexEntities"
                        DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_TYPE_BEN_CODES" Include="BENEFIT_CODES,FLEX_BENEFIT_TYPES"
                        OnInserting="edsFlextypeBenCode_CUDFunction" OnUpdating="edsFlextypeBenCode_CUDFunction"
                        OrderBy="it.BENEFIT_CODES.BEN_CODE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgFlexBenefitTypes" DbType="Int32" Name="FLX_BEN_ID"
                                PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsBenCode" runat="server" ConnectionString="name=AdminFlexEntities"
                        DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="BENEFIT_CODES" OrderBy="it.BEN_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfFlxBenEdit" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
