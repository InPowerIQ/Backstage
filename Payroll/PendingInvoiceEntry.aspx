<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PendingInvoiceEntry.aspx.vb"
    Inherits="Payroll_PendingInvoiceEntry" %>

<%@ Register Src="~/Tools/Payroll/ucCbPayrollGroups.ascx" TagPrefix="UC" TagName="ucCbPayrollGroups" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPendingInvoiceEntry" runat="server">
    <telerik:RadScriptManager ID="rsmPendingInvoiceEntry" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPendingInvoiceEntry" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPendingInvoiceEntry" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPendingInvoiceEntry">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPendingInvoiceEntry" LoadingPanelID="ralpPendingInvoiceEntry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPendingInvoiceEntry" runat="server">
        <script language="javascript" type="text/javascript">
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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function rgPendInvEntry_OnGridCreated(sender, args) {
                var scrollarea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var compareHt = window.innerHeight;
                if (400 > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if ($find("rgPendInvEntry").get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = $find("rgPendInvEntry").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgPendInvEntry_OnGridCreated($find("<%= rgPendInvEntry.ClientID%>"), ' ');
            }

            function PayrollGroups_SelectedIndexChanged(sender, eventArgs) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("ucCbPayrollGroups_rcbPayrollGroups", "lblGrpName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                }
            }

            function PayrollGroups_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById(sender.get_id().replace("ucCbPayrollGroups_rcbPayrollGroups", "lblGrpName")).innerHTML = "";
                }
            }

            function rcbChargeCodes_OnClientSelectedIndexChanged(sender, eventArgs) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbChargeCodes", "lblChgDesc")).innerHTML = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function cvGroupForGrid_ClientValidationFunction(sender, args) {
                var rcbGroups = $find(sender.id.replace("cvGroupForGrid", "ucCbPayrollGroups_rcbPayrollGroups"));
                if (rcbGroups.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            function rgPendInvEntry_OnCommand(sender, args) {

                if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgPendInvEntry")) {
                        return false;
                    }

                    /// validate if amount entered is zero
                    if ($find("<%=rgPendInvEntry.ClientID %>").get_masterTableView().get_insertItem() != null) {
                        var l_child = $find("<%= rgPendInvEntry.ClientID %>").get_masterTableView().get_insertItem().cells[0].firstChild;
                        if (l_child != undefined) {

                            var rntbAmount = l_child.id.replace("PerformInsertButton", "rntbAmount");

                            if ($find(rntbAmount).get_value() == 0) {
                                alert("Please enter Invoice Amount - which should not be ZERO");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                    else if ($find("<%=rgPendInvEntry.ClientID %>").get_masterTableView().get_editItems() != null) {
                        var l_child = $find("<%= rgPendInvEntry.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                        if (l_child != undefined) {

                            var rntbAmount = l_child.id.replace("UpdateButton", "rntbAmount");

                            if ($find(rntbAmount).get_value() == 0) {
                                alert("Please enter Invoice Amount - which should not be ZERO");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPendingInvoiceEntry" width="100%" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPendInvEntry" runat="server" DataSourceID="edsPendingInvEntry"
                        PagerStyle-Visible="true" AutoGenerateColumns="False" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowSorting="true" PageSize="15" AllowPaging="true"
                        AllowFilteringByColumn="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" />
                            <ClientEvents OnGridCreated="rgPendInvEntry_OnGridCreated" OnCommand="rgPendInvEntry_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" FrozenColumnsCount="3" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgPendInvEntry" />
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsPendingInvEntry" CommandItemDisplay="Top"
                            AllowMultiColumnSorting="true" DataKeyNames="PAY_ADDL_CHG_ID, CLIENT_PAY_INFO_ID"
                            EditMode="InPlace" InsertItemPageIndexAction="ShowItemOnCurrentPage">
                            <CommandItemSettings AddNewRecordText="Add Pending Invoice Entry" RefreshText="" />
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPendInvEnt"
                                    InsertText="Save">
                                    <HeaderStyle Width="60px" />
                                    <ItemStyle Width="60px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM" FilterControlAltText="Filter CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM column"
                                    AutoPostBackOnFilter="true" HeaderText="Group" SortExpression="CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM"
                                    UniqueName="CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <UC:ucCbPayrollGroups ID="ucCbPayrollGroups" runat="server" width="80%" />
                                        <asp:Label ID="lblrfvGrp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:CustomValidator ID="cvGroupForGrid" runat="server" ErrorMessage="Please select a Group"
                                            Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="" ValidateEmptyText="true"
                                            ClientValidationFunction="cvGroupForGrid_ClientValidationFunction" ForeColor="Red"
                                            ValidationGroup="vgPendInvEntry" Display="Dynamic"></asp:CustomValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE" FilterControlAltText="Filter PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE column"
                                    HeaderText="Charge for" SortExpression="PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbChargeCodes" runat="server" DataTextField="PAY_ADDL_CHG_CODE"
                                            TabIndex="2" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" OnClientSelectedIndexChanged="rcbChargeCodes_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" DataValueField="PAY_ADDL_CHG_CODE_ID"
                                            DataSourceID="edsPayAddChargCode" HighlightTemplatedItems="true" DropDownWidth="480px"
                                            SelectedValue='<%# Bind("PAY_ADDL_CHG_CODE_ID") %>' EmptyMessage="Select" Width="80%"
                                            Height="300px">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblHdrCode" runat="server" Text=" Code "></asp:Label>
                                                        </td>
                                                        <td style="width: 300px;" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text=" Description "></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_ADDL_CHG_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 300px;">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvChargeCodes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvChargeCodes" runat="server" ErrorMessage="Please select Charge for"
                                            ValidationGroup="vgPendInvEntry" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbChargeCodes"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayAddlChgCode" runat="server" Text='<%# Eval("PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayAddlChgCode" runat="server" Text='<%# Eval("PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                    HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmount" runat="server" Text='<%# Bind("AMOUNT") %>'
                                            TabIndex="3" Type="Number" MaxLength="9" NumberFormat-DecimalDigits="2" Width="85%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAmnt" runat="server" ErrorMessage="Please enter Invoice Amount"
                                            ValidationGroup="vgPendInvEntry" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbAmount"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmount" runat="server" Text='<%# Bind("AMOUNT") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="1" Type="Number" MaxLength="9" NumberFormat-DecimalDigits="2" Width="85%"
                                            Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvEdAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAmnt" runat="server" ErrorMessage="Please enter Invoice Amount"
                                            ValidationGroup="vgPendInvEntry" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbAmount"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmount" runat="server" Text='<%#string.Format("{0:n2}", Eval("AMOUNT") )%>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                    AutoPostBackOnFilter="true" HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbComment" runat="server" Text='<%# Bind("COMMENTS") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="4" MaxLength="128" Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvComment" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvComment" runat="server" ErrorMessage="Please enter Comments"
                                            ValidationGroup="vgPendInvEntry" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbComment"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbComment" runat="server" Text='<%# Bind("COMMENTS") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="2" MaxLength="128" Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvComment" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvComment" runat="server" ErrorMessage="Please enter Comments"
                                            ValidationGroup="vgPendInvEntry" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbComment"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblbComments" runat="server" Text='<%# Eval("COMMENTS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    AutoPostBackOnFilter="true" HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" DefaultInsertValue="NEW">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbStatus" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("STATUS").CurrentFilterValue %>'
                                            Width="90%" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                            MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbStatus_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PROCESSED" Value="PROCESSED" />
                                                <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPayeeCategory" runat="server">
                                            <script type="text/javascript">
                                                function rcbStatus_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("STATUS", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("STATUS", args.get_item().get_value(), "StartsWith");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("STATUS") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("STATUS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAY_ADDL_CHARGE_CODES.DESCRIPTION" FilterControlAltText="Filter PAY_ADDL_CHARGE_CODES.DESCRIPTION column"
                                    HeaderText="Charge Desc" SortExpression="PAY_ADDL_CHARGE_CODES.DESCRIPTION" UniqueName="PAY_ADDL_CHARGE_CODES.DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblChgDesc" runat="server" Text='<%# Eval("PAY_ADDL_CHARGE_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblChgDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChgDesc" runat="server" Text='<%# Eval("PAY_ADDL_CHARGE_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_HDRS.DESCRIPTION" FilterControlAltText="Filter PAYROLL_HDRS.DESCRIPTION column"
                                    HeaderText="Payroll Desc" SortExpression="PAYROLL_HDRS.DESCRIPTION" UniqueName="PAYROLL_HDRS.DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayDesc" runat="server" Text='<%# Eval("PAYROLL_HDRS.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblPayDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayDesc" runat="server" Text='<%# Eval("PAYROLL_HDRS.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_HDRS.PAY_START_DATE" FilterControlAltText="Filter PAYROLL_HDRS.PAY_START_DATE column"
                                    AutoPostBackOnFilter="true" HeaderText="Pay Start Date" SortExpression="PAYROLL_HDRS.PAY_START_DATE"
                                    UniqueName="PAYROLL_HDRS.PAY_START_DATE" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    DataType="System.DateTime">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblStrtDate" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblStrtDate" runat="server" Text='<%# Eval("PAYROLL_HDRS.PAY_START_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStrtDate" runat="server" Text='<%# Eval("PAYROLL_HDRS.PAY_START_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_HDRS.PAY_END_DATE" FilterControlAltText="Filter PAYROLL_HDRS.PAY_END_DATE column"
                                    AutoPostBackOnFilter="true" HeaderText="Pay End Date" SortExpression="PAYROLL_HDRS.PAY_END_DATE"
                                    DataType="System.DateTime" UniqueName="PAYROLL_HDRS.PAY_END_DATE" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEndDate" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEndDate" runat="server" Text='<%# Eval("PAYROLL_HDRS.PAY_END_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEndDate" runat="server" Text='<%# Eval("PAYROLL_HDRS.PAY_END_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_INFO.GROUPS.NAME" FilterControlAltText="Filter CLIENT_PAYROLL_INFO.GROUPS.NAME column"
                                    HeaderText="Group Name" SortExpression="CLIENT_PAYROLL_INFO.GROUPS.NAME" UniqueName="CLIENT_PAYROLL_INFO.GROUPS.NAME"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_INFO.GROUPS.NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_INFO.GROUPS.NAME") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeletePendInvEnt" ConfirmTextFormatString="Are you sure you want to delete the Group : {0} ?"
                                    ConfirmTextFields="CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPendingInvEntry" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableFlattening="False" EntitySetName="PAYROLL_ADDITIONAL_CHARGES" Include="CLIENT_PAYROLL_INFO,CLIENT_PAYROLL_INFO.GROUPS,PAY_ADDL_CHARGE_CODES,PAYROLL_HDRS"
                        EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.PAYROLL_HDRS.PAY_START_DATE desc, it.CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM, it.PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="CLIENT_PAY_INFO_ID" DbType="Int32" DefaultValue="" />
                            <asp:Parameter Name="ADJUST_FOR" DbType="String" />
                            <asp:Parameter Name="STATUS" DbType="String" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayAddChargCode" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableFlattening="False" EntitySetName="PAY_ADDL_CHARGE_CODES" OrderBy="it.PAY_ADDL_CHG_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
