<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewInvoice.aspx.vb" Inherits="PM_ViewInvoice" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmViewInvoice" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewInvoice" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewInvoice" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewInvoice">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewInvoice" LoadingPanelID="ralpViewInvoice" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="lnkAppliedAmount">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewInvoice" LoadingPanelID="ralpViewInvoice" />
                        <telerik:AjaxUpdatedControl ControlID="rwAppliedAmtDetails" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewInvoice" runat="server">
            <script type="text/javascript">

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                // Modified By Vignesh Babu.S.S on 12-27-2016 To adjust the Grid Height Due to Page Scroll
                function GridCreated(sender, args) {
                    var browserWinHeight, decidedHt;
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
                    if ($telerik.findElement($find("<%= rgInvoices.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight - 250;
                    }
                    else {
                        decidedHt = browserWinHeight - 250;
                    }

                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    GridCreated($find("<%= rgInvoices.ClientID %>"), '');
                }


                function OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkView") >= 0) {
                        args.set_enableAjax(false);
                    }

                    if (args.get_eventTarget().indexOf("lnkAttachDoc_2") >= 0) {
                        args.set_enableAjax(false);
                    }
                    if (args.get_eventTarget().indexOf("btnFormsPDF") >= 0) {
                        args.set_enableAjax(false);
                    }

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

                // Added By Vignesh Babu.S.S on 12-27-2016 To Check the F8 Key Press
                function rgInvoices_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        rbGetRecord.click();
                    }
                }

                // Added By Vignesh Babu.S.S on 12-27-2016 To restrict the grid rebind when there is no filter values given
                function rbGetRecord_OnClientClicking(sender, args) {
                    
                    if ($telerik.$($find("rgInvoices").get_element()).find(".rgFilterRow").length != "0") {
                        var rgRceipts = $find("<%= rgInvoices.ClientId %>");
                        var filterRow = $telerik.$(rgRceipts.get_element()).find(".rgFilterRow");
                        var rcbPortalViewFlag = $telerik.findElement(filterRow[0], "rcbPortalViewFlag");
                        var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                        var hc_name = $telerik.findElement(filterRow[0], "hc_name");
                        var amd_facility_code = $telerik.findElement(filterRow[0], "amd_facility_code");
                        var ClaimSource = $telerik.findElement(filterRow[0], "ClaimSource");
                        var pm_inv_id = $telerik.findElement(filterRow[0], "pm_inv_id");
                        var invoice_date = $telerik.findElement(filterRow[0], "invoice_date");
                        var rcbInvoiceType = $telerik.findElement(filterRow[0], "rcbInvoiceType");
                        var invoice_amount = $telerik.findElement(filterRow[0], "invoice_amount");
                        var Charges = $telerik.findElement(filterRow[0], "Charges");
                        var Collections = $telerik.findElement(filterRow[0], "Collections");
                        var rcbInvoiceStatus = $telerik.findElement(filterRow[0], "rcbInvoiceStatus");
                        var period_from = $telerik.findElement(filterRow[0], "period_from");
                        var period_to = $telerik.findElement(filterRow[0], "period_to");
                        var rcbIncRevShareFlag = $telerik.findElement(filterRow[0], "rcbIncRevShareFlag");
                        var state = $telerik.findElement(filterRow[0], "state");
                        var mailing_instructions = $telerik.findElement(filterRow[0], "mailing_instructions");
                        var memo = $telerik.findElement(filterRow[0], "memo");
                        var creation_date = $telerik.findElement(filterRow[0], "creation_date");
                        var created_by = $telerik.findElement(filterRow[0], "created_by");
                        var check_num = $telerik.findElement(filterRow[0], "chk_number");
                        var check_amount = $telerik.findElement(filterRow[0], "amount_chk");
                        var check_date = $telerik.findElement(filterRow[0], "chk_date");
                        var check_status= $telerik.findElement(filterRow[0], "chk_status");
                        rcbIncRevShareFlag.value = rcbIncRevShareFlag.value == "All" ? "All" : rcbIncRevShareFlag.value;
                        rcbInvoiceStatus.value = rcbInvoiceStatus.value == "All" ? "All" : rcbInvoiceStatus.value;
                        rcbInvoiceType.value = rcbInvoiceType.value == "All" ? "All" : rcbInvoiceType.value;
                        rcbPortalViewFlag.value = rcbPortalViewFlag.value == "All" ? "All" : rcbPortalViewFlag.value;
                        if (grp_num.value == "" && hc_name.value == "" && amd_facility_code.value == "" && ClaimSource.value == "" && pm_inv_id.value == "" && invoice_date.value == ""
                            && rcbInvoiceType.value == "" && invoice_amount.value == "" && Charges.value == "" && Collections.value == "" && rcbInvoiceStatus.value == ""
                            && period_from.value == "" && period_to.value == "" && rcbIncRevShareFlag.value == "" && state.value == ""
                            && mailing_instructions.value == "" && memo.value == "" && created_by.value == "" && creation_date.value == ""
                            && rcbPortalViewFlag.value == "" && check_num.value == "" && check_amount.value == "" && check_date.value == "" && check_status.value == "") {
                            alert("Please enter any one filter criteria.");                           
                           args.set_cancel(true);
                        }
                        else{
                             $find("<%= ralpViewInvoice.ClientID %>").show("<%= tblViewInvoice.ClientID %>");
                        }
                    }
                    else {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);
                    }
                    
                }
                function hideLoader() {
                    $("#ralpViewInvoice").hide();
                }

                function cbPortal_view_flag_onclick(sender, args) {
                    var rgInvoices = $find("<%=rgInvoices.ClientID %>").get_masterTableView();
                    var RowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                    if (rgInvoices.get_dataItems()[RowIndex].get_selected())
                        rgInvoices.get_dataItems()[RowIndex].set_selected(false);
                    else
                        rgInvoices.get_dataItems()[RowIndex].set_selected(true);
                }

                function rgInvoices_OnCommand(sender, args) {
                    if ((args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                        if ($find("<%= rgInvoices.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            alert("Please save or cancel changes");
                            args.set_cancel(true);
                        }
                    }
                }
                function rgInvoices_OnRowClick(sender, args) {
                    sender.ClientSettings.Selecting.AllowRowSelect = false;
                    sender.ClientSettings.EnableRowHoverStyle = true;
                 } 
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table width="100%" style="table-layout:fixed">
                <tr>
                    <td>
                        <telerik:RadButton runat="server" ID="rbGetRecord" Text="Get Record (F8)" ToolTip="Get Record (F8)"
                            OnClientClicking="rbGetRecord_OnClientClicking" Width="120px">
                        </telerik:RadButton>
                        
                    </td>
                    <td align="right">
                        <asp:ImageButton ID="ibExportToExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif" Height="25px" Width="25px" OnClick="ibExportToExcel_Click" ToolTip="Export To Excel" />
                    </td>
                </tr>
            </table>
            <table id="tblViewInvoice" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <div style="position: absolute; top: 40px; left: 15px;">
                            <table width="100%" id="tblCommandItem" runat="server">
                                <tr>
                                    <td valign="top" style="white-space: nowrap">
                                        <asp:CheckBox ID="chkShowCancel" runat="server" Text="Show Cancelled" ForeColor="White"
                                            AutoPostBack="true" Checked="false" />
                                    </td>
                                </tr>
                            </table>
                        </div>
                        <telerik:RadGrid ID="rgInvoices" runat="server" DataSourceID="sdsInvoices" GroupPanelPosition="Top"
                            OnKeyDown="rgInvoices_OnKeyDown(event);" ResolvedRenderMode="Classic" AutoGenerateColumns="False"
                            Width="100%" AllowFilteringByColumn="false" AllowSorting="True" AllowMultiRowSelection="true" AllowPaging="true" PageSize="100" PagerStyle-AlwaysVisible="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgInvoices_OnCommand" OnRowClick ="rgInvoices_OnRowClick" />
                                <Scrolling UseStaticHeaders="true" AllowScroll="True" FrozenColumnsCount="4" />
                                <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                            </ClientSettings>
                            <MasterTableView DataSourceID="sdsInvoices" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                HeaderStyle-Wrap="false" AllowMultiColumnSorting="True" DataKeyNames="pm_inv_id,name,invoice_date,invoicing_type,hc_name,period_from,period_to"
                                CommandItemDisplay="Top">
                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="65px" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="School Can View?" DataField="portal_view_flag"
                                        FilterControlAltText="Filter portal_view_flag column" UniqueName="portal_view_flag"
                                        FilterControlWidth="95%" SortExpression="portal_view_flag" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbPortal_view_flag" runat="server" onclick="return cbPortal_view_flag_onclick(this);"
                                                AutoPostBack="false" Checked='<%# IIF (Eval("portal_view_flag")= "Y", "True", "False" ) %>' />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbPortalViewFlag" runat="server" Width="95%" Filter="StartsWith"
                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("portal_view_flag").CurrentFilterValue %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemStyle Width="80px" HorizontalAlign="Center" />
                                        <HeaderStyle Width="80px" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="View">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkView" runat="server" Text="View" CommandName="View" ForeColor="Blue"></asp:LinkButton>
                                        </ItemTemplate>
                                        <ItemStyle Width="45px" VerticalAlign="Top" />
                                        <HeaderStyle Width="45px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Export" UniqueName="Export" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkAttachDoc_2" runat="server" Text="Summary" ForeColor="Blue"
                                                CommandName="Summary"></asp:LinkButton>
                                            <asp:Label ID="lblSeparater" runat="server" Text="/"></asp:Label>
                                            <asp:LinkButton ID="btnFormsPDF" runat="server" Text="Details" ForeColor="Blue" CommandName="Details"></asp:LinkButton>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="115px" />
                                        <HeaderStyle Width="115px" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                        HeaderText="Group #" UniqueName="grp_num" FilterControlWidth="73%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="hc_name" FilterControlAltText="Filter hc_name column"
                                        HeaderText="Health Center" UniqueName="hc_name" FilterControlWidth="91%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="300px" VerticalAlign="Top" />
                                        <HeaderStyle Width="300px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                     <telerik:GridBoundColumn DataField="amd_facility_code" FilterControlAltText="Filter amd_facility_code column"
                                        HeaderText="Health Center Code" UniqueName="amd_facility_code" FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClaimSource" FilterControlAltText="Filter ClaimSource column"
                                        HeaderText="Claim Source" UniqueName="ClaimSource" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                        <ItemStyle HorizontalAlign="Left" Width="75px" VerticalAlign="Top" />
                                        <HeaderStyle HorizontalAlign="Center" Width="75px" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="pm_inv_id" FilterControlAltText="Filter pm_inv_id column"
                                        HeaderText="Invoice Ref#" UniqueName="pm_inv_id" FilterControlWidth="60%" AutoPostBackOnFilter="false">
                                        <ItemStyle HorizontalAlign="Right" Width="70px" VerticalAlign="Top" />
                                        <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    
                                    <telerik:GridDateTimeColumn DataField="invoice_date" HeaderText="Invoice Date"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="78%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="invoice_date"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="invoice_date" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="period_from" HeaderText="Period From"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="78%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="period_from"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="period_from" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>
                                    
                                    <telerik:GridDateTimeColumn DataField="period_to" HeaderText="Period To"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="78%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="period_from"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="period_to" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>

                                   
                                    <telerik:GridTemplateColumn DataField="invoicing_type" FilterControlAltText="Filter invoicing_type column"
                                        HeaderText="Invoice Type" UniqueName="invoicing_type" FilterControlWidth="50%"
                                        SortExpression="invoicing_type" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvoiceType" runat="server" SkinID="NoBold" Text='<%# Eval("invoicing_type").ToString.Replace("_", " ") %>'></asp:Label>
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbInvoiceType" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("invoicing_type").CurrentFilterValue %>'
                                                Width="65px" DropDownWidth="75px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="DUE FROM" Value="DUE_FROM" />
                                                    <telerik:RadComboBoxItem Text="DUE TO" Value="DUE_TO" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemStyle Width="75px" VerticalAlign="Top" />
                                        <HeaderStyle Width="75px" HorizontalAlign="Center" VerticalAlign="Top" wrap="true"/>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="invoice_amount" FilterControlAltText="Filter invoice_amount column"
                                        HeaderText="Invoice Amount" UniqueName="invoice_amount" FilterControlWidth="70%"
                                        SortExpression="invoice_amount" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvoiceAmt" runat="server" SkinID="NoBold" Text='<%# Eval("invoice_amount", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                        <HeaderStyle Width="100px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Charges" FilterControlAltText="Filter Charges column"
                                        HeaderText="Miscellaneous Charges" UniqueName="Charges" FilterControlWidth="70%"
                                        SortExpression="Charges" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCharges" runat="server" SkinID="NoBold" Text='<%# Eval("Charges", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="95px" />
                                        <HeaderStyle Width="95px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Collections" FilterControlAltText="Filter Collections column"
                                        SortExpression="Collections" HeaderText="Collections" UniqueName="Collections"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCollection" runat="server" SkinID="NoBold" Text='<%# Eval("Collections", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="95px" />
                                        <HeaderStyle Width="95px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                        SortExpression="status" HeaderText="Status" UniqueName="status" FilterControlWidth="50%"
                                        AutoPostBackOnFilter="false">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbInvoiceStatus" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" Width="90px">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                    <telerik:RadComboBoxItem Text="APPROVED" Value="APPROVED" />
                                                    <telerik:RadComboBoxItem Text="CANCELLED" Value="CANCELLED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemStyle Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="chk_number" FilterControlAltText="Filter chk_number column"
                                        HeaderText="Check #" UniqueName="chk_number" FilterControlWidth="68%" AutoPostBackOnFilter="false" SortExpression="chk_number">
                                        <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Right" />
                                        <HeaderStyle Width="100px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="amount_chk" FilterControlAltText="Filter amount_chk column"
                                        HeaderText="Check Amount" UniqueName="amount_chk" FilterControlWidth="70%"
                                        SortExpression="amount_chk" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCheckAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                        <HeaderStyle Width="110px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn DataField="chk_date" HeaderText="Check Date"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="83%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="chk_date"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="chk_date" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>
                                   
                                     <telerik:GridBoundColumn DataField="chk_status" FilterControlAltText="Filter chk_status column"
                                        SortExpression="chk_status" HeaderText="Check Status" UniqueName="chk_status" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="false">
                                        <ItemStyle Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="Included_rev_share_flag" FilterControlAltText="Filter Included_rev_share_flag column"
                                        HeaderText="Include Rev Share?" UniqueName="Included_rev_share_flag" FilterControlWidth="90%"
                                        SortExpression="Included_rev_share_flag" AutoPostBackOnFilter="false">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbIncRevShareFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Included_rev_share_flag").CurrentFilterValue %>'
                                                Width="90px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbIncludeRevFlag" runat="server" Checked='<%# IIF(Eval("included_rev_share_flag") = "Y", "True", "False") %>'
                                                onclick="javascript:return false;" />
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Wrap="true" Width="100px" VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                        HeaderText="State" UniqueName="state" FilterControlWidth="65%"
                                        AutoPostBackOnFilter="false">
                                        <ItemStyle Width="80px" VerticalAlign="Top" />
                                        <HeaderStyle Width="80px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="mailing_instructions" FilterControlAltText="Filter mailing_instructions column"
                                        HeaderText="Mailing Instructions" UniqueName="mailing_instructions" FilterControlWidth="88%"
                                        AutoPostBackOnFilter="false">
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                        <HeaderStyle Width="200px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                        HeaderText="Memo" UniqueName="memo" FilterControlWidth="88%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                        <HeaderStyle Width="200px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter created_by column"
                                        HeaderText="Created By" UniqueName="created_by" FilterControlWidth="88%"
                                        AutoPostBackOnFilter="false" SortExpression="created_by">
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                        <HeaderStyle Width="200px" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn DataField="creation_date" HeaderText="Creation Date"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="83%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="creation_date"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="creation_date" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="200px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>                                    
                                </Columns>
                                <HeaderStyle HorizontalAlign="Center" Font-Bold="True"></HeaderStyle>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <telerik:RadGrid ID="rgShare" runat="server" AutoGenerateColumns="true" ShowFooter="true"
                            Style="display: none;">
                            <ExportSettings OpenInNewWindow="true" FileName="Summary">
                            </ExportSettings>
                            <MasterTableView CommandItemDisplay="None" ShowGroupFooter="true" ShowHeader="false">
                                <CommandItemSettings ShowExportToExcelButton="true" />
                                <GroupByExpressions>
                                    <telerik:GridGroupByExpression>
                                        <GroupByFields>
                                            <telerik:GridGroupByField FieldName="grouping_type" HeaderText="" SortOrder="Descending" />
                                        </GroupByFields>
                                        <SelectFields>
                                            <telerik:GridGroupByField FieldName="grouping_type" HeaderText="" />
                                        </SelectFields>
                                    </telerik:GridGroupByExpression>
                                </GroupByExpressions>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsInvoices" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <telerik:RadButton runat="server" ID="rbSave" Text="Save" ToolTip="Save" Width="80px">
                        </telerik:RadButton>
                        <telerik:RadButton runat="server" ID="rbCancel" Text="Cancel" ToolTip="Cancel" Width="80px">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgExcelInvoice" runat="server" AutoGenerateColumns="true" Style="display: none;">
                            <ExportSettings OpenInNewWindow="true" FileName="Invoice" Excel-Format="Xlsx">
                            </ExportSettings>
                            <MasterTableView CommandItemDisplay="None" AlternatingItemStyle-BackColor="White">
                                <CommandItemSettings ShowExportToExcelButton="true" />
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfPortalViewFlag" runat="server" />
                        <asp:HiddenField ID="hfInvoiceType" runat="server" />
                        <asp:HiddenField ID="hfInvoiceStatus" runat="server" />
                        <asp:HiddenField ID="hfIncRevShareFlag" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
