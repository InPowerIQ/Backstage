<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalAttachmentTypes.aspx.vb"
    Inherits="Admin_PortalAttachmentTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPortalAttachmentTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="RadScrAdminService" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdminServices" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAdminServices" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPortalAttachmentTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPortalAttachmentTypes" LoadingPanelID="ralpAdminServices" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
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

                function rgPortalAttachTypes_OnGridCreated(sender, args) {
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 160) + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPortalAttachTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("ValidatePortalAttach")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortalAttachmentTypes" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalAttachTypes" runat="server" DataSourceID="edsPortalAttachTypes"
                        AllowFilteringByColumn="false" DataKeyNames="PORT_ATT_TYP_ID" AllowSorting="True"
                        Width="100%">
                        <ValidationSettings ValidationGroup="ValidatePortalAttach"></ValidationSettings>
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgPortalAttachTypes_OnGridCreated" OnCommand="rgPortalAttachTypes_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_ATT_TYP_ID" DataSourceID="edsPortalAttachTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                            AllowAutomaticDeletes="true" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Portal Attachment Type" RefreshText="">
                            </CommandItemSettings>
                            <CommandItemTemplate>
                                <table id="tblAdminNewaTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Portal Attachment Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Portal Attachment Type"
                                                ToolTip="Add Portal Attachment Type"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPortalAttachClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPortalAttachShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PortalAttachmentEdit">
                                    <HeaderStyle Width="55px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PORT_ATT_TYP_CODE" FilterControlAltText="Filter PORT_ATT_TYP_CODE column"
                                    HeaderText="Code" SortExpression="PORT_ATT_TYP_CODE" UniqueName="PORT_ATT_TYP_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAttTypeCode" runat="server" Width="80%" TabIndex="1" Text='<%# Bind("PORT_ATT_TYP_CODE") %>'
                                            MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqPortalAttach" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPortalAttach" runat="server" ControlToValidate="rtbAttTypeCode"
                                            ValidationGroup="ValidatePortalAttach" ErrorMessage="Please enter Code" ForeColor="Red"
                                            Display="Dynamic" Font-Bold="false"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAttTypeCode" runat="server" SkinID="NoBold" Text='<%# Eval("PORT_ATT_TYP_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="15%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="80%" TabIndex="2" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ValidationGroup="ValidatePortalAttach" ErrorMessage="Please enter Description"
                                            Display="Dynamic" ForeColor="Red" Font-Bold="false"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="40%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_ORDER column"
                                    HeaderText="Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDispOrder" Width="50%" TabIndex="3" runat="server"
                                            EnabledStyle-HorizontalAlign="Right" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            NumberFormat-DecimalDigits="0" Text='<%# Bind("DISPLAY_ORDER") %>'>
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblReqDispOrder" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDispOrder" runat="server" ControlToValidate="rntbDispOrder"
                                            ValidationGroup="ValidatePortalAttach" ErrorMessage="Please enter Order" ForeColor="Red"
                                            Display="Dynamic" Font-Bold="false"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisplayOrder" SkinID="NoBold" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="10%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MODULE_NAME" FilterControlAltText="Filter MODULE_NAME column"
                                    HeaderText="Module Name" SortExpression="MODULE_NAME" UniqueName="MODULE_NAME"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbModuleName" SkinID="NoBold" TabIndex="4" Style="text-transform: uppercase"
                                            MaxLength="50" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("MODULE_NAME") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblModuleName" runat="server" SkinID="NoBold" Text='<%# Eval("MODULE_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="20%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="QUEUED_FLAG" FilterControlAltText="Filter QUEUED_FLAG column"
                                    AutoPostBackOnFilter="true" HeaderText="Queued ?" SortExpression="QUEUED_FLAG"
                                    UniqueName="QUEUED_FLAG" FilterControlWidth="50%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbQueuedFlag" Width="100%" runat="server" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("QUEUED_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbQueuedFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbQueuedFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbQueuedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("QUEUED_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("QUEUED_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkEditQueuedFlag" runat="server" TabIndex="5" Checked='<%# If(Eval("QUEUED_FLAG") Is DBNull.Value, "False", IIF(Eval("QUEUED_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkItemQueuedFlag" runat="server" Checked='<%# If(Eval("QUEUED_FLAG") Is DBNull.Value, "False", IIF(Eval("QUEUED_FLAG") = "Y", "True", "False")) %>'
                                            Enabled="false" /></ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="9%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CALLING_TYPE" FilterControlAltText="Filter CALLING_TYPE column"
                                        HeaderText="Calling Type" SortExpression="CALLING_TYPE" UniqueName="CALLING_TYPE" FilterControlWidth="60%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCallingType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                AppendDataBoundItems="true" Width="65px" DropDownWidth="65px" SelectedValue='<%# Bind("CALLING_TYPE") %>'
                                                EmptyMessage="Select" TabIndex="6" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="RDF" Value="RDF" />
                                                    <telerik:RadComboBoxItem runat="server" Text="TRDX" Value="TRDX" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfCallingType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCallingType" runat="server" ControlToValidate="rcbCallingType"
                                                ErrorMessage="Please Select Calling Type" ForeColor="Red" Display="Dynamic" ValidationGroup="ValidatePortalAttach"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCallingType" runat="server" SkinID="NoBold" Text='<%# Eval("CALLING_TYPE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" Width="9%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                    CommandName="Delete" UniqueName="PortalAttachmentDelete" ConfirmTextFields="PORT_ATT_TYP_CODE"
                                    ConfirmTextFormatString="Are you sure you want to delete the Portal Attachment Type - {0}? ">
                                    <HeaderStyle Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsPortalAttachTypes" runat="server" DefaultContainerName="AdminPortalEntities"
            EnableDelete="True" EnableFlattening="False" OrderBy="it.DISPLAY_ORDER" EnableInsert="True"
            EnableUpdate="True" EntitySetName="PORTAL_ATTACHMENT_TYPES">
            <InsertParameters>
                <asp:Parameter Name="QUEUED_FLAG" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="QUEUED_FLAG" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
