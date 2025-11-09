<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexObjTestTable.aspx.vb"
    Inherits="Admin_FlexObjTestTable" %>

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
    <form id="fmFlexObj" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFlxObj" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbFlexObj" runat="server">
            <script language="javascript" type="text/javascript">

                var AllowRowSelect = "Y";
                var SelectedIndex;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    rgFlxObjHdrs_OnGridCreated($find("<%= rgFlxObjHdrs.ClientID %>"), '');
                    rgFlexObjDetail_OnGridCreated($find("<%= rgFlexObjDetail.ClientID %>"), '');
                }

                function rgFlxObjHdrs_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (220 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (220 * 0.67) + "px";
                    }
                    if ($find("<%= rgFlxObjHdrs.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgFlxObjHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgFlexObjDetail_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (230 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (230 * 0.67) + "px";
                    }
                    if ($find("<%= rgFlexObjDetail.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgFlexObjDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                function lnkFlxHdrCmdItmTxt_OnClientClick(sender) {
                    if ($find("<%= rgFlxObjHdrs.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select before adding Flex Objective Test Object");
                        return false;
                    }
                }

                function rgFlxObjHdrs_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgFlxObjHdrs_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgFlxObjHdrs_OnCommand(sender, args) {
                    if (args.get_commandName() == "InitInsert" || args.get_commandName() == "Edit") {

                        if (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }

                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgFlexObj")) {
                            args.set_cancel(true);
                        }
                    }

                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function AddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfAllowEdit.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexObj" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramFlexObj" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFlexObj">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFlexObj" LoadingPanelID="ralpFlexObj" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblFlexObj" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFlxObjHdrs" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsFlxObjHdrs"
                        GridLines="None" Width="60%">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" />
                            <ClientEvents OnGridCreated="rgFlxObjHdrs_OnGridCreated" OnRowClick="rgFlxObjHdrs_OnRowClick"
                                OnRowSelecting="rgFlxObjHdrs_OnRowSelecting" OnCommand="rgFlxObjHdrs_OnCommand" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgFlexObj" />
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="FLX_OBJ_HDR_ID" DataSourceID="edsFlxObjHdrs" EditMode="InPlace">
                            <CommandItemSettings />
                            <CommandItemTemplate>
                                <table id="tblFlxCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Flex Objective Test Object" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkFlxCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Flex Objective Test Object"
                                                SkinID="NoBold" OnClientClick="return AddNewRecordButton_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkFlxClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkFlxFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter FlxObjEditColumn column"
                                    InsertText="Save" UpdateText="Update" UniqueName="FlxObjEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FLX_OBJ_CODE" FilterControlAltText="Filter FLX_OBJ_CODE column"
                                    HeaderText="Code" SortExpression="FLX_OBJ_CODE" UniqueName="FLX_OBJ_CODE" FilterControlWidth="60%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" Style="text-transform: uppercase" runat="server"
                                            TabIndex="1" MaxLength="10" Resize="None" Text='<%# Bind("FLX_OBJ_CODE") %>'
                                            Width="60%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgFlexObj"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("FLX_OBJ_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="85%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" Style="text-transform: uppercase" runat="server"
                                            TabIndex="2" MaxLength="60" Resize="None" Text='<%# Bind("DESCRIPTION") %>' Width="85%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgFlexObj"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="35%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="35%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter FlxObjDeletecolumn column"
                                    UniqueName="FlxObjDeletecolumn" ConfirmTextFields="FLX_OBJ_CODE" ConfirmTextFormatString="Are you sure want to delete the Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <br />
                    <telerik:RadGrid ID="rgFlexObjDetail" runat="server" DataSourceID="edsFlexOblDetails"
                        CellSpacing="0" GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" Width="55%">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgFlexObjDetail_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgFlexObjDetail" />
                        <MasterTableView DataSourceID="edsFlexOblDetails" AutoGenerateColumns="False" DataKeyNames="FLX_OBJ_DET_ID"
                            AllowMultiColumnSorting="True" CommandItemDisplay="Top" EditMode="InPlace">
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <CommandItemSettings AddNewRecordText="Add Flex Objective Test Header" />
                            <CommandItemTemplate>
                                <table id="tblFlxCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Flex Objective Test Header" CommandName="InitInsert" OnClientClick="return lnkFlxHdrCmdItmTxt_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkFlxHdrCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Flex Objective Test Header"
                                                SkinID="NoBold" OnClientClick="return lnkFlxHdrCmdItmTxt_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkFlxHdrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkFlxHdrFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter FlexObjHdrEditColumn column"
                                    InsertText="Save" UpdateText="Update" UniqueName="FlexObjHdrEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="6%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="6%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="RANGE" DataType="System.Decimal" FilterControlAltText="Filter RANGE column"
                                    HeaderText="Range" SortExpression="RANGE" UniqueName="RANGE" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="45%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbRange" runat="server" Text='<%# Bind("RANGE") %>'
                                            NumberFormat-DecimalDigits="0" MaxLength="3" Width="40%" TabIndex="1">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvRange" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRange" runat="server" ControlToValidate="rntbRange"
                                            ErrorMessage="Please enter Range" Display="Dynamic" ForeColor="Red" ValidationGroup="vgFlexObjDetail"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRange" runat="server" SkinID="NoBold" Text='<%# Eval("RANGE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="10%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SAFE_HARBOR" DataType="System.Decimal" FilterControlAltText="Filter SAFE_HARBOR column"
                                    HeaderText="Safe Harbor" SortExpression="SAFE_HARBOR" UniqueName="SAFE_HARBOR"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="45%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSafeHarbor" runat="server" Text='<%# Bind("SAFE_HARBOR") %>'
                                            MaxLength="5" Width="40%" NumberFormat-DecimalDigits="2" TabIndex="2">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSafeHarbor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSafeHarbor" runat="server" ControlToValidate="rntbSafeHarbor"
                                            ErrorMessage="Please enter Safe Harbor" Display="Dynamic" ForeColor="Red" ValidationGroup="vgFlexObjDetail"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSafeHarbor" runat="server" SkinID="NoBold" Text='<%# Eval("SAFE_HARBOR") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="15%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="UNSAFE_HARBOR" DataType="System.Decimal" FilterControlAltText="Filter UNSAFE_HARBOR column"
                                    HeaderText="Unsafe Harbor" SortExpression="UNSAFE_HARBOR" UniqueName="UNSAFE_HARBOR"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="45%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbUnSafeHarbor" NumberFormat-DecimalDigits="2" runat="server"
                                            TabIndex="3" Culture="en-US" Text='<%# Bind("UNSAFE_HARBOR") %>' MaxLength="5"
                                            Width="40%">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvUnsafeHarbor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvUnsafeHarbor" runat="server" ControlToValidate="rntbUnSafeHarbor"
                                            ErrorMessage="Please enter Unsafe Harbor" Display="Dynamic" ForeColor="Red" ValidationGroup="vgFlexObjDetail"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUnSafeHarbor" runat="server" SkinID="NoBold" Text='<%# Eval("UNSAFE_HARBOR") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="15%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="RANGE"
                                    ConfirmTextFormatString="Are you sure want to delete the Range - {0}?" FilterControlAltText="Filter FlexObjHdrDeletecolumn column"
                                    UniqueName="FlexObjHdrDeletecolumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:HiddenField ID="hfAllowEdit" runat="server" />
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsFlexOblDetails" runat="server" ConnectionString="name=AdminFlexEntities"
            DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_IRS_OBJ_TBL_DETAILS">
            <InsertParameters>
                <asp:ControlParameter ControlID="rgFlxObjHdrs" Name="FLX_OBJ_HDR_ID" DbType="Int32"
                    PropertyName="SelectedValue" />
            </InsertParameters>
            <UpdateParameters>
                <asp:ControlParameter ControlID="rgFlxObjHdrs" Name="FLX_OBJ_HDR_ID" DbType="Int32"
                    PropertyName="SelectedValue" />
            </UpdateParameters>
        </asp:EntityDataSource>
        <asp:EntityDataSource ID="edsFlxObjHdrs" runat="server" ConnectionString="name=AdminFlexEntities"
            DefaultContainerName="AdminFlexEntities" OnInserting="edsFlxObjHdrs_CUDFuntion" OnUpdating="edsFlxObjHdrs_CUDFuntion"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="FLEX_IRS_OBJ_TBL_HDRS" Include="FLEX_IRS_OBJ_TBL_DETAILS">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
