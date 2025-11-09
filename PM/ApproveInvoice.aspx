<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ApproveInvoice.aspx.vb"
    Inherits="PM_ApproveInvoice" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadWindowManager ID="rwmConfirmText" runat="server">
        </telerik:RadWindowManager>
        <telerik:RadScriptManager ID="rsmApproveInvoice" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpApproveInvoice" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramApproveInvoice" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblApproveInvoice">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblApproveInvoice" LoadingPanelID="ralpApproveInvoice" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbApproveInvoice" runat="server">
            <script type="text/javascript">
                function rgApproveInvoice_OnGridCreated(sender, args) {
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
                    var gridHeight = browserWinHeight * 0.6;
                    if (scrollArea != null) {
                        if (gridHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                        }
                        else {
                            scrollArea.style.height = gridHeight + "px";
                        }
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

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkView") >= 0)
                        args.set_enableAjax(false);
                }

                function rbApprove_OnClientClicking(sender, args) {
                    var rgApproveInvoice = $find('<%=rgApproveInvoice.ClientID %>').get_masterTableView();
                    if (rgApproveInvoice.get_selectedItems().length > 0) {
                        if (!confirm("Are you sure you want to Approve the Invoice(s)?"))
                            args.set_cancel(true);
                    }
                    else {
                        alert("Please select atleast one Invoice");
                        args.set_cancel(true);
                    }
                }

                function rbCancel_OnClientClicking(sender, args) {
                    var rgApproveInvoice = $find('<%=rgApproveInvoice.ClientID %>').get_masterTableView();
                    if (rgApproveInvoice.get_selectedItems().length > 0) {
                        if (!confirm("Are you sure you want to cancel the Invoice(s)?"))
                            args.set_cancel(true);
                    }
                    else {
                        alert("Please select atleast one Invoice");
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rgApproveInvoice_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbgetRecords.click();
                    }
                }

                function lnkView_OnClientClick(sender, itemIndex) {
                    $find("<%= ralpApproveInvoice.ClientID %>").show("<%= tblApproveInvoice.ClientID %>");
                    var rgApproveInvoice = $find("<%= rgApproveInvoice.ClientID %>");
                    rgApproveInvoice.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                    var InvoiceId = rgApproveInvoice.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("pm_inv_id");
                    var ParamList = "+P_PM_INV_ID= " + InvoiceId;                 
                    PageMethods.RunApproveInvoiceReport(ParamList, RunTelerikReporSuccess, RunTelerikReportFailure);
                    return false;
                }

                function RunTelerikReporSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find("<%= ralpApproveInvoice.ClientID %>").hide("<%= tblApproveInvoice.ClientID %>");
                }

                function RunTelerikReportFailure(result) {
                    $find("<%= ralpApproveInvoice.ClientID %>").hide("<%= tblApproveInvoice.ClientID %>");
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblApproveInvoice" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadButton ID="rbgetRecords" runat="server" Text="Get Records (F8)">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgApproveInvoice" runat="server" DataSourceID="sdsApproveInvoice"
                        AllowSorting="true" Width="100%" GroupPanelPosition="Top" AutoGenerateColumns="false"
                        AllowMultiRowSelection="true" AllowFilteringByColumn="false" resolvedrendermode="Classic" OnKeyDown="rgApproveInvoice_OnKeyDown(event);">
                        <ClientSettings ClientEvents-OnGridCreated="rgApproveInvoice_OnGridCreated">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" FrozenColumnsCount="6" UseStaticHeaders="true" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView Width="100%" DataKeyNames="pm_inv_id,invoice_date" ClientDataKeyNames="pm_inv_id,invoice_date" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <td align="right" width="70px" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="68px" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;" width="20px">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridTemplateColumn DataField="portal_view_flag" HeaderText="School Can View?" UniqueName="portal_view_flag"
                                    AutoPostBackOnFilter="false" FilterControlWidth="50px" FilterControlAltText="Filter column column"
                                    CurrentFilterFunction="StartsWith" SortExpression="portal_view_flag">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPortal_view_flag" runat="server" Enabled="true" Checked='<%# IIF(Eval("portal_view_flag")="Y","TRUE","FALSE") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSchlCanViewFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("portal_view_flag").CurrentFilterValue %>'
                                            Width="100%" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkView" runat="server" Text="View" ForeColor="Blue" CommandName="View"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="grp_num" FilterControlWidth="60px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Group#" UniqueName="grp_num" CurrentFilterFunction="StartsWith"
                                    SortExpression="grp_num">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="hc_name" FilterControlWidth="200px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Health Center" UniqueName="hc_name" CurrentFilterFunction="StartsWith"
                                    SortExpression="hc_name">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ClaimSource" FilterControlAltText="Filter ClaimSource column"
                                    HeaderText="Claim Source" UniqueName="ClaimSource" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pm_inv_id" FilterControlWidth="60px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Invoice Ref#" UniqueName="pm_inv_id"
                                    CurrentFilterFunction="EqualTo" SortExpression="pm_inv_id">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="invoice_date" FilterControlWidth="60px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Invoice Date" UniqueName="invoice_date"
                                    CurrentFilterFunction="EqualTo" SortExpression="invoice_date" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="invoicing_type" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="Invoice Type"
                                    SortExpression="invoicing_type" UniqueName="invoicing_type" FilterControlWidth="60px">
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvType" runat="server" Text='<%# Eval("invoicing_type").ToString.Replace("_", " ") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInvoiceType" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("invoicing_type").CurrentFilterValue %>'
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="DUE FROM" Value="DUE_FROM" />
                                                <telerik:RadComboBoxItem Text="DUE TO" Value="DUE_TO" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="invoice_amount" FilterControlWidth="60px"
                                    FilterControlAltText="Filter column column" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false"
                                    HeaderText="Invoice Amount" DataType="System.Decimal" UniqueName="invoice_amount"
                                    SortExpression="invoice_amount">
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvAmt" runat="server" Text='<%#String.Format("{0:n2}", Eval("invoice_amount")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="status" FilterControlWidth="100px" FilterControlAltText="Filter column column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" HeaderText="Status"
                                    AllowFiltering="false" UniqueName="status" SortExpression="status">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="period_from" FilterControlWidth="60px" FilterControlAltText="Filter column column"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" HeaderText="Period From"
                                    UniqueName="period_from" SortExpression="period_from" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="period_to" FilterControlWidth="60px" FilterControlAltText="Filter column column"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" HeaderText="Period To"
                                    UniqueName="period_to" DataFormatString="{0:MM-dd-yyyy}" SortExpression="period_to">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="included_rev_share_flag" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="Include Rev Share?"
                                    SortExpression="included_rev_share_flag" UniqueName="included_rev_share_flag"
                                    FilterControlWidth="40px">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbIncRevShareFlag" runat="server" MaxLength="5" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("included_rev_share_flag").CurrentFilterValue %>'
                                            Width="80px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRevShareFlag" runat="server" Checked='<%# IIF(Eval("included_rev_share_flag")="Y","TRUE","FALSE") %>'
                                            onclick="javascript:return false;" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="mailing_instructions" FilterControlWidth="100px"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Mailing Instructions" SortExpression="mailing_instructions"
                                    UniqueName="mailing_instructions">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="memo" FilterControlWidth="100px" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="false" HeaderText="Memo" UniqueName="memo" CurrentFilterFunction="StartsWith"
                                    SortExpression="memo">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="creation_date" FilterControlWidth="70px" FilterControlAltText="Filter creation_date column"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" HeaderText="Creation Date"
                                    UniqueName="creation_date" SortExpression="creation_date" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsApproveInvoice" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td width="100%" align="center">
                    <telerik:RadButton ID="rbApprove" runat="server" Text="Approve Invoice(s)" ToolTip="Approve Invoice"
                        OnClientClicking="rbApprove_OnClientClicking">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel Invoice(s)" Style="text-align: center"
                        ToolTip="Cancel Invoice" OnClientClicking="rbCancel_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfInvoiceType" runat="server" />
                    <asp:HiddenField ID="hfincludedrevshare" runat="server" />
                    <asp:HiddenField ID="hfSchoolCanView" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
        <asp:HiddenField ID="hfParam" runat="server" />
    </form>
</body>
</html>
