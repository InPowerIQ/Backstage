<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InvoiceDetailsReport.aspx.vb"
    Inherits="PM_InvoiceDetailsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmViewInv" runat="server">
        <telerik:RadScriptManager ID="rsmViewInvoice" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInvDetail" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewInvoice" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="divViewInv">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divViewInv" LoadingPanelID="ralpInvDetail" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <asp:HiddenField ID="hfGrpNum" runat="server" />
        <telerik:RadScriptBlock ID="rsbViewInvoice" runat="server">
            <script type="text/javascript">

                //Redirect to WelcomeScreen.aspx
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
                    GridCreated();
                }
                window.onresize = function () {
                    GridCreated();
                }


                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("ExportToExcelButton") >= 0)
                        || (args.get_eventTarget().indexOf("ExportToPdfButton") >= 0)
                        || (args.get_eventTarget().indexOf("lnkView") >= 0)
                    )
                        args.set_enableAjax(false);

                }

                function GridCreated() {
                    var InvGrigHgt;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                    var otherCtrolHt = 180;

                    var InvHgt = (browserWinHeight - otherCtrolHt) * 0.35;
                    if ($find("<%= rgInvoices.ClientID %>") != null) {
                    var InvScrollArea = $find("<%= rgInvoices.ClientID %>").GridDataDiv;
                    var InvdataHeight = $find("<%= rgInvoices.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (InvHgt > InvdataHeight) {
                        InvScrollArea.style.height = InvdataHeight + 17 + "px";
                        InvGrigHgt = InvdataHeight + 17;
                    }
                    else {
                        InvScrollArea.style.height = InvHgt + "px";
                        InvGrigHgt = InvHgt;
                    }
                    InvScrollArea.scrollTop = rgInvoicescrollpos;

                }


                var InvDetHgt = (browserWinHeight - otherCtrolHt - 130) - InvGrigHgt;
                if ($find("<%= rgRevShareDetail.ClientID %>") != null) {
                    var InvdetailScrollArea = $find("<%= rgRevShareDetail.ClientID %>").GridDataDiv;
                    var InvdetaildataHeight = $find("<%= rgRevShareDetail.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (InvDetHgt > InvdetaildataHeight) {
                        InvdetailScrollArea.style.height = InvdetaildataHeight + 17 + "px";
                        $find("<%= rgRevShareDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgRevShareDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                    }
                    else {
                        InvdetailScrollArea.style.height = InvDetHgt + "px";
                        $find("<%= rgRevShareDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                        }
                    }
                }


                function rtsRevInvDetails_OnClientTabSelected(sender, args) {
                    GridCreated();

                }

                function rgRevShareDetail_onCommand(sender, args) {
                }

                var rgInvoicescrollpos;
                function rgInvoice_OnScroll(sender, args) {

                    rgInvoicescrollpos = args.scrollTop;
                }

                function lnkView_OnClient(sender, itemIndex) {
                    $find("<%= ralpInvDetail.ClientID %>").show("<%= divViewInv.ClientID %>");
                    var rgInvoices = $find("<%= rgInvoices.ClientID %>");
                    rgInvoices.clearSelectedItems();
                    rgInvoices.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                    var InvoiceId = rgInvoices.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("pm_inv_id");
                    var ParamList = "+P_PM_INV_ID= " + InvoiceId;
                    PageMethods.RunInvoiceDetailsReport(ParamList, RunTelerikReporSuccess, RunTelerikReportFailure);
                    return false;
                }

                function RunTelerikReporSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpInvDetail.ClientID %>").hide("<%= divViewInv.ClientID %>");
                }

                function RunTelerikReportFailure(result) {
                    $find("<%= ralpInvDetail.ClientID %>").hide("<%= divViewInv.ClientID %>");
                    alert(result.get_message());
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }

                function rgInvoices_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbGetInvoiceDetailsReport.click();
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div id="divViewInv" runat="server">
            <table id="tblViewInvoice" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td valign="top">
                        <telerik:RadButton ID="rbGetInvoiceDetailsReport" runat="server" Text="Get Invoice Details Report (F8)">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <div style="position: absolute; top: 35px; left: 15px;">
                            <table width="200%" id="tblCommandItem" runat="server">
                                <tr>
                                    <td>
                                        <asp:CheckBox ID="chkShowCancel" runat="server" Text="Show Cancelled" ForeColor="White"
                                            AutoPostBack="true" Checked="false" />
                                    </td>
                                </tr>
                            </table>
                        </div>
                        <telerik:RadGrid ID="rgInvoices" runat="server" GroupPanelPosition="Top"
                            ResolvedRenderMode="Classic" AutoGenerateColumns="False" Width="100%" AllowFilteringByColumn="True"
                            AllowSorting="True" OnKeyDown="rgInvoices_OnKeyDown(event);">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <ClientEvents OnGridCreated="GridCreated" OnScroll="rgInvoice_OnScroll" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling UseStaticHeaders="true" AllowScroll="True" FrozenColumnsCount="5" />
                            </ClientSettings>
                            <MasterTableView HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                CommandItemDisplay="Top" HeaderStyle-Wrap="false" AllowMultiColumnSorting="True"
                                DataKeyNames="pm_inv_id,invoice_date,invoicing_type,invoice_amount,period_from,period_to"
                                ClientDataKeyNames="pm_inv_id,invoice_date">
                                <CommandItemTemplate>
                                    <table id="tblinvoicedetail" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 1%"></td>
                                            <td style="white-space: nowrap; width: 5%;"></td>
                                            <td align="right" style="white-space: nowrap; width: 120%;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 5%">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh"/>
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkView" runat="server" OnClientClick="lnkView_OnClient" Text="View"
                                                CommandName="View" ForeColor="Blue"></asp:LinkButton>
                                        </ItemTemplate>
                                        <ItemStyle Width="60px" VerticalAlign="Top" />
                                        <HeaderStyle Width="60px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                        HeaderText="Group#" UniqueName="grp_num" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        <HeaderStyle Width="100px" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                        HeaderText="Group Name" UniqueName="name" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        <HeaderStyle Width="200px" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="hc_name" FilterControlAltText="Filter hc_name column"
                                        HeaderText="Health Center" UniqueName="hc_name" FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        <HeaderStyle Width="300px" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClaimSource" FilterControlAltText="Filter ClaimSource column"
                                        HeaderText="Claim Source" UniqueName="ClaimSource" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                        <ItemStyle HorizontalAlign="Left" Width="95px" VerticalAlign="Top" />
                                        <HeaderStyle HorizontalAlign="Center" Width="95px" Wrap="True" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="pm_inv_id" FilterControlAltText="Filter pm_inv_id column"
                                        HeaderText="Invoice Ref#" UniqueName="pm_inv_id" FilterControlWidth="65%" AutoPostBackOnFilter="false">
                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="invoice_date" FilterControlAltText="Filter invoice_date column"
                                        HeaderText="Invoice Date" UniqueName="invoice_date" FilterControlWidth="70%"
                                        SortExpression="invoice_date" AllowSorting="true" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvoiceDate" runat="server" SkinID="NoBold" Text='<%# Eval("invoice_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="invoicing_type" FilterControlAltText="Filter invoicing_type column"
                                        HeaderText="Invoice Type" UniqueName="invoicing_type" FilterControlWidth="70%"
                                        SortExpression="invoicing_type" AllowSorting="true" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvoiceType" runat="server" SkinID="NoBold" Text='<%# Eval("invoicing_type").ToString.Replace("_"," ") %>'></asp:Label>
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbInvoiceType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("invoicing_type").CurrentFilterValue %>'
                                                Width="85px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="DUE FROM" Value="DUE_FROM" />
                                                    <telerik:RadComboBoxItem Text="DUE TO" Value="DUE_TO" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </FilterTemplate>
                                        <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        <HeaderStyle Width="100px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="invoice_amount" FilterControlAltText="Filter invoice_amount column"
                                        HeaderText="Invoice Amount" UniqueName="invoice_amount" FilterControlWidth="70%"
                                        SortExpression="invoice_amount" AllowSorting="true" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblInvoiceAmt" runat="server" SkinID="NoBold" Text='<%# Eval("invoice_amount","{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Charges" FilterControlAltText="Filter Charges column"
                                        SortExpression="Charges" HeaderText="Miscellaneous Charges" UniqueName="Charges"
                                        FilterControlWidth="70%" AllowSorting="true" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCharges" runat="server" SkinID="NoBold" Text='<%# Eval("Charges","{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                        <HeaderStyle Width="150px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Collections" FilterControlAltText="Filter Collections column"
                                        SortExpression="Collections" HeaderText="Collections" UniqueName="Collections"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCollection" runat="server" SkinID="NoBold" Text='<%# Eval("Collections","{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                        <HeaderStyle Width="110px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                        SortExpression="status" HeaderText="Status" UniqueName="status" FilterControlWidth="50%"
                                        AutoPostBackOnFilter="false">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbInvoiceStatus" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'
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
                                    <telerik:GridTemplateColumn DataField="period_from" FilterControlAltText="Filter period_from column"
                                        SortExpression="period_from" HeaderText="Period From" UniqueName="period_from"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPeriodFrom" runat="server" SkinID="NoBold" Text='<%# Eval("period_from", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="100px" Wrap="True" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="period_to" FilterControlAltText="Filter period_to column"
                                        SortExpression="period_to" HeaderText="Period To" UniqueName="period_to" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPeriodTo" runat="server" SkinID="NoBold" Text='<%# Eval("period_to", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="100px" VerticalAlign="Top" />
                                        <HeaderStyle Width="100px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Included_rev_share_flag" FilterControlAltText="Filter Included_rev_share_flag column"
                                        HeaderText="Include Rev Share?" UniqueName="Included_rev_share_flag" FilterControlWidth="70%"
                                        SortExpression="Included_rev_share_flag" AutoPostBackOnFilter="false">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbIncinRev" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Included_rev_share_flag").CurrentFilterValue %>'
                                                Width="50px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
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
                                        <HeaderStyle Wrap="true" Width="100px" HorizontalAlign="Center" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="mailing_instructions" FilterControlAltText="Filter mailing_instructions column"
                                        HeaderText="Mailing Instructions" UniqueName="mailing_instructions" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="false">
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                        <HeaderStyle Wrap="true" Width="200px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                        HeaderText="Memo" UniqueName="memo" FilterControlWidth="50%" AutoPostBackOnFilter="false">
                                        <HeaderStyle Width="200px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                        SortExpression="creation_date" HeaderText="Creation Date" UniqueName="creation_date"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCreationDate" runat="server" SkinID="NoBold" Text='<%# Eval("creation_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="110px" VerticalAlign="Top" />
                                        <HeaderStyle Width="110px" Wrap="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                                <HeaderStyle HorizontalAlign="Center" Font-Bold="True"></HeaderStyle>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsInvoices" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfInvoiceType" runat="server" />
                        <asp:HiddenField ID="hfStatus" runat="server" />
                        <asp:HiddenField ID="hfincludedrevshare" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblInv" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsRevInvDetails" runat="server" MultiPageID="rmpRevInv"
                            OnClientTabSelected="rtsRevInvDetails_OnClientTabSelected" SelectedIndex="0"
                            AutoPostBack="false">
                            <Tabs>
                                <telerik:RadTab Text="Revenue Share Details" runat="server" PageViewID="rpvRevShare">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Invoice Details" runat="server" PageViewID="rpvInvDetail">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpRevInv" runat="server" SelectedIndex="0" Width="100%">
                            <telerik:RadPageView ID="rpvRevShare" runat="server" Width="100%">
                                <telerik:RadGrid ID="rgRevShareDetail" runat="server" DataSourceID="sdsRevShareDetail"
                                    Width="100%" AllowFilteringByColumn="false" AllowSorting="true" AutoGenerateColumns="false">
                                    <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" IgnorePaging="True"
                                        FileName="Invoice_Report" Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in"
                                        Pdf-PageLeftMargin="0.5in" Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
                                        <Pdf PageWidth="1650" PaperSize="A4" PageHeight="900" />
                                    </ExportSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="GridCreated" OnCommand="rgRevShareDetail_onCommand" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" Width="100%"
                                        DataSourceID="sdsRevShareDetail" CommandItemDisplay="Top">
                                        <CommandItemTemplate>
                                            <div>
                                                <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                    <tr>
                                                        <td align="right" width="93%">
                                                            <asp:LinkButton ID="lnkAdrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="width: 80%; white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkAdrFilter" runat="server" Text="Show Filter" Visible="true"
                                                                CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right">
                                                            <asp:ImageButton ID="ExportToExcelButton" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                CommandName="ExportToExcelCommandName" ToolTip="Export to Excel" />
                                                        </td>
                                                        <td align="right" width="5%" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="type" FilterControlAltText="Filter type column"
                                                FilterControlWidth="60%" HeaderStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                HeaderText="Type" SortExpression="type" UniqueName="type">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="clm_num" FilterControlAltText="Filter clm_num column"
                                                FilterControlWidth="70%" HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                                HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                HeaderText="Claim #" SortExpression="clm_num" UniqueName="clm_num">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="proc_grp_name" FilterControlAltText="Filter proc_grp_name column"
                                                FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="Procedure Group Name" SortExpression="proc_grp_name"
                                                HeaderStyle-Width="180px" UniqueName="proc_grp_name">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="entered_prc_code" FilterControlAltText="Filter entered_prc_code column"
                                                HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Right" HeaderStyle-HorizontalAlign="Center"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                HeaderText="Proc Code" SortExpression="entered_prc_code" UniqueName="entered_prc_code">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="dos" FilterControlAltText="Filter dos" FilterControlWidth="75%"
                                                HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Center" HeaderStyle-HorizontalAlign="Center"
                                                AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderText="DOS" DataFormatString="{0:MM-dd-yyyy}"
                                                SortExpression="dos" UniqueName="dos">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ChargeAmount" HeaderStyle-Width="100px" DataFormatString="{0:N2}"
                                                ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center"
                                                AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderText="Charge Amount"
                                                SortExpression="ChargeAmount" UniqueName="ChargeAmount">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ins_paid" HeaderStyle-Width="100px" DataFormatString="{0:N2}"
                                                ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center"
                                                AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderText="Ins Paid"
                                                SortExpression="ins_paid" UniqueName="ins_paid">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="school_cost" FilterControlAltText="Filter school_cost column"
                                                HeaderStyle-Width="80px" DataFormatString="{0:N2}" ItemStyle-HorizontalAlign="Right"
                                                FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="School Cost" SortExpression="school_cost"
                                                UniqueName="school_cost">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="less_school_cost" FilterControlAltText="Filter less_school_cost column"
                                                HeaderStyle-Width="80px" DataFormatString="{0:N2}" ItemStyle-HorizontalAlign="Right"
                                                FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="Less School Cost" SortExpression="less_school_cost"
                                                UniqueName="less_school_cost">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="school_perc" FilterControlAltText="Filter school_perc column"
                                                HeaderStyle-Width="80px" DataFormatString="{0:N2}" ItemStyle-HorizontalAlign="Right"
                                                FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="School %" SortExpression="school_perc"
                                                UniqueName="school_perc">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="school_share_amount" FilterControlAltText="Filter school_share_amount column"
                                                HeaderStyle-Width="100px" DataFormatString="{0:N2}" ItemStyle-HorizontalAlign="Right"
                                                FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="School Share" SortExpression="school_share_amount"
                                                UniqueName="school_share_amount">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="our_perc" FilterControlAltText="Filter our_perc column"
                                                HeaderStyle-Width="80px" DataFormatString="{0:N2}" ItemStyle-HorizontalAlign="Right"
                                                FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="Vivature %" SortExpression="our_perc"
                                                UniqueName="our_perc">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="our_amt" FilterControlAltText="Filter our_amt column"
                                                FilterControlWidth="70%" HeaderStyle-Width="100px" DataFormatString="{0:N2}"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderText="Vivature Share" SortExpression="our_amt"
                                                UniqueName="our_amt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="stu_name" FilterControlAltText="Filter stu_name column"
                                                FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px" HeaderText="Student Name"
                                                SortExpression="stu_name" UniqueName="stu_name">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                                FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px" HeaderText="Carrier Name"
                                                ItemStyle-Wrap="true" SortExpression="CarrierName" UniqueName="CarrierName">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="provName" FilterControlAltText="Filter provName"
                                                FilterControlWidth="70%" HeaderStyle-Width="200px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                HeaderText="Provider Name" SortExpression="clm_num" UniqueName="provName">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Allocationdate" FilterControlAltText="Filter Allocationdate"
                                                FilterControlWidth="75%" HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Center"
                                                HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                HeaderText="Charge Posted date" DataFormatString="{0:MM-dd-yyyy}" SortExpression="Allocationdate"
                                                UniqueName="Allocationdate">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_address_1" FilterControlAltText="Filter car_address_1 column"
                                                FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="250px" HeaderText="Carrier Address 1"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false" SortExpression="car_address_1"
                                                UniqueName="car_address_1">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_address_2" FilterControlAltText="Filter car_address_2 column"
                                                FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="250px" HeaderText="Carrier Address 2"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false" SortExpression="car_address_2"
                                                UniqueName="car_address_2">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_city" FilterControlAltText="Filter car_city column"
                                                FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="180px" HeaderText="Carrier City"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false" SortExpression="car_city"
                                                UniqueName="car_city">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_state" FilterControlAltText="Filter car_state column"
                                                FilterControlWidth="50%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="60px" HeaderText="Carrier State"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false" SortExpression="car_state"
                                                UniqueName="car_state">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="car_zip" FilterControlAltText="Filter car_zip column"
                                                ItemStyle-HorizontalAlign="Left" FilterControlWidth="65%" HeaderStyle-HorizontalAlign="Center"
                                                AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                HeaderText="Carrier Zip" ItemStyle-Wrap="false" SortExpression="car_zip" UniqueName="car_zip">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvInvDetail" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgInvoicedetail" runat="server" DataSourceID="sdsInvoiceDetail"
                                                AllowSorting="true" AutoGenerateColumns="false" Width="800px">
                                                <MasterTableView AllowMultiColumnSorting="true">
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="inv_description" FilterControlAltText="Filter inv_description column"
                                                            FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                            HeaderStyle-Width="600px" HeaderStyle-Font-Bold="true" HeaderText="Invoice Description"
                                                            ItemStyle-HorizontalAlign="Left" SortExpression="inv_description" UniqueName="inv_description">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="due_to" FilterControlAltText="Filter due_to column"
                                                            HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Right" HeaderStyle-HorizontalAlign="Center"
                                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                                            DataFormatString="{0:N2}" HeaderText="Due To" SortExpression="due_to" UniqueName="due_to">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="due_from" FilterControlAltText="Filter due_from column"
                                                            HeaderStyle-Width="100px" FilterControlWidth="70%" DataFormatString="{0:N2}"
                                                            ItemStyle-HorizontalAlign="Right" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                            HeaderStyle-Font-Bold="true" HeaderText="Due From" SortExpression="due_from"
                                                            UniqueName="due_from">
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                        <asp:SqlDataSource ID="sdsRevShareDetail" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                              v.type			        type
                                              , v.amd_clm_hdr_id	    clm_num
                                              , v.description		    proc_grp_name
                                              , v.entered_prc_code		entered_prc_code
                                              , TRUNC(v.dos)		            dos
                                              , v.charge_amount			    ChargeAmount
                                              , v.school_cost			    school_cost
                                              , v.less_school_cost			less_school_cost
                                              , v.school_percentage			school_perc
                                              , v.school_share_amount		school_share_amount
                                              , v.our_percentage			our_perc
                                              , v.our_share_amount			our_amt
                                              , v.ins_paid
                                              , v.student_name			    stu_name
                                              , v.carrier_name		        CarrierName	
                                              , v.provider_name			    provName
                                              , TRUNC(v.allocation_date)	Allocationdate
                                              , v.car_address_1     car_address_1
                                              , v.car_address_2     car_address_2
                                              ,  v.car_city         car_city
                                              ,  v.car_state        car_state
                                              ,  v.car_zip          car_zip
                                    FROM 
                                                vw_pm_inv_details v
                                    WHERE 
                                                v.pm_inv_id = :P_PM_INV_ID
                                                AND v.grouping_type IN ('REV', 'REV_EXCESS') 
                                    ORDER BY 
                                                v.disp_seq, v.description ">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="rgInvoices" Name="P_PM_INV_ID" DbType="Int32" PropertyName="SelectedValue"
                                    DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsInvoiceDetail" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                            v.inv_description
                                            , TO_NUMBER(DECODE(v.due_to_school, 0, NULL, v.due_to_school))        due_to           
                                            , TO_NUMBER(DECODE(v.due_to_vivature, 0, NULL, v.due_to_vivature))    due_from          
                                        FROM 
                                            vw_pm_inv_summary v 
                                        WHERE
                                            v.pm_inv_id =:P_PM_INV_ID 
                                        ORDER BY
                                            v.disp_seq, v.inv_description">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="rgInvoices" Name="P_PM_INV_ID" DbType="Int32" PropertyName="SelectedValue"
                                    DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
        </div>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfparam" runat="server" />
    </form>
</body>
</html>
