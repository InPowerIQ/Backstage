<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnpostedERA.aspx.vb" Inherits="PM_UnpostedERA" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnpostedERA" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUnpostedERA" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUnpostedERA" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUnpostedERA" runat="server">
            <ClientEvents OnRequestStart="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnpostedERA">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnpostedERA" LoadingPanelID="ralpUnpostedERA" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUnpostedERA" runat="server">
            <script type="text/javascript">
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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgERAClaims_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 230;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkPreview") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null || $find("<%= rdpToDate.ClientID%>").get_selectedDate() == null) {
                        alert("Please select From Date and To Date");
                        return false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUnpostedERA" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" AutoPostBack="false">
                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please enter From Date"
                                    ControlToValidate="rdpFromDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgUnpostedERA"
                                    Font-Size="8pt" Font-Names="verdana"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" AutoPostBack="false">
                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please enter To Date"
                                    ControlToValidate="rdpToDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgUnpostedERA"
                                    Font-Size="8pt" Font-Names="verdana"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgUnpostedERA"
                                    ForeColor="Red" Type="Date" ControlToCompare="rdpFromDate" ErrorMessage="To Date should be <br>greater than From Date"></asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetERA" runat="server" Text="Get ERA" ValidationGroup="vgUnpostedERA"
                                    ToolTip="Get ERA" TabIndex="3">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgERAClaims" runat="server" CellSpacing="0" GridLines="None"
                                    ShowFooter="true" AllowFilteringByColumn="false" AllowSorting="true" Width="100%"
                                    AllowMultiRowSelection="true">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgERAClaims_OnGridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                        AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top" ExpandCollapseColumn-Display="false"
                                        DataKeyNames="edi_era_id">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblTitle" runat="server" Text="Unposted ERAs"></asp:Label>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;" width="95%">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" HeaderStyle-Wrap="false"
                                                UniqueName="PreviewERA" ItemStyle-Wrap="false" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px" ItemStyle-Width="50px">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkPreview" runat="server" Text="Preview" ForeColor="Blue" CommandName="Preview"
                                                        ToolTip="Preview the ERA" />
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="check_date" HeaderText="Check Date" DataFormatString="{0:MM-dd-yyyy}"
                                                FilterControlWidth="70%" HeaderStyle-Width="100px" DataType="System.DateTime"
                                                AutoPostBackOnFilter="true" PickerType="DatePicker" SortExpression="check_date"
                                                FilterDateFormat="MM-dd-yyyy" UniqueName="ERADate" ItemStyle-HorizontalAlign="Center"
                                                ItemStyle-VerticalAlign="Top" EnableTimeIndependentFiltering="true" ItemStyle-Width="100px"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="payer_id" FilterControlAltText="Filter payer_id column"
                                                AllowFiltering="true" HeaderText="Payer ID" SortExpression="payer_id" UniqueName="PayerID"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="payer_name" FilterControlAltText="Filter payer_name column"
                                                AllowFiltering="true" HeaderText="Payer Name" SortExpression="payer_name" UniqueName="PayerName"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="170px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="payee_name" FilterControlAltText="Filter payee_name column"
                                                AllowFiltering="true" HeaderText="Payee Name" SortExpression="payee_name" UniqueName="PayeeName"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                FooterText="Total Amount">
                                                <HeaderStyle Width="170px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="top" />
                                                <FooterStyle Font-Bold="true" HorizontalAlign="Right" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="total_payment_amt" FilterControlAltText="Filter total_payment_amt column"
                                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                FilterControlWidth="75%" HeaderText="Amount" SortExpression="total_payment_amt"
                                                UniqueName="Amount" DataFormatString="{0:n2}" FooterAggregateFormatString="{0:n2}"
                                                Aggregate="Sum">
                                                <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="top" />
                                                <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="check_number" FilterControlAltText="Filter check_number column"
                                                AllowFiltering="true" HeaderText="Check #" SortExpression="check_number" UniqueName="check_number"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsERAClaims" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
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
