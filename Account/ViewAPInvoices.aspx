<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewAPInvoices.aspx.vb"
    Inherits="Account_ViewAPInvoices" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewAPINV" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewAPINV" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewAPINV" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewAPINV">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewAPINV" LoadingPanelID="ralpViewAPINV" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewAPINV" LoadingPanelID="ralpViewAPINV" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rwInvDetails" LoadingPanelID="ralpViewAPINV" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblInvDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblInvDetails" LoadingPanelID="ralpViewAPINV" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewAPINV" runat="server">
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function rgViewAPINV_OnGridCreated(sender, args) {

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
                    var otherCtrlHt = 200;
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

                function rgInvDetails_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (350 < dataHeight) {
                        scrollArea.style.height = 350 + "px";
                    }
                    else {
                        scrollArea.style.height = dataHeight + "px";
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbDetails_OnClientClicked(sender, args) {
                    document.getElementById("<%=hfInvID.ClientID %>").value = $find("<%= rgViewAPINV.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("InvID");
                }

                function rwInvDetails_OnClientShow(sender, args) {
                    rgInvDetails_OnGridCreated($find("<%= rgInvDetails.ClientID %>"), '');
                }


                function rgViewAPINV_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbViewAPInvioce.click();
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewAPInv" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadButton ID="rbViewAPInvioce" runat="server" Text="Get Records (F8)">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgViewAPINV" runat="server" DataSourceID="sdsViewAPInv" AllowSorting="true"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowPaging="true" PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-Visible="true"
                        PagerStyle-AlwaysVisible="true" OnKeyDown="rgViewAPINV_OnKeyDown(event);">
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true">
                            </Scrolling>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgViewAPINV_OnGridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgAPInv" />
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="InvID" ClientDataKeyNames="InvID"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblTitle" runat="server" Text="View AP Invoices"></asp:Label>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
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
                                <telerik:GridTemplateColumn DataField="Exported" FilterControlAltText="Filter Exported column"
                                    AutoPostBackOnFilter="false" HeaderText="Exp?"
                                    SortExpression="Exported" UniqueName="Exported">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbExp" runat="server" Checked='<%# IIF(Eval("Exported")="Y","True","False") %>'
                                            Enabled="False" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbExp" runat="server" Checked='<%# IIF(Eval("Exported")="Y","TRUE","FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbExp" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("Exported").CurrentFilterValue %>'
                                            Width="60px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                     </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Transmitted" FilterControlAltText="Filter Transmitted column"
                                    AutoPostBackOnFilter="false" HeaderText="Trans?"
                                    SortExpression="Transmitted" UniqueName="Transmitted">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbTrans" runat="server" Checked='<%# IIF(Eval("Transmitted")="Y","True","False") %>'
                                            Enabled="False" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbTrans" runat="server" Checked='<%# IIF(Eval("Transmitted")="Y","TRUE","FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTrans" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("Transmitted").CurrentFilterValue %>'
                                            Width="60px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                     </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="InvNum" FilterControlAltText="Filter InvNum column"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    HeaderText="Inv Num" SortExpression="InvNum" UniqueName="InvNum" FilterControlWidth="70px">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="True" />
                                    <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="InvDate" FilterControlAltText="Filter InvDate column"
                                    HeaderText="Inv Date" SortExpression="InvDate" UniqueName="InvDate" AutoPostBackOnFilter="false"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                    DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" HeaderText="Invoice Amt"
                                    SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}" FilterControlWidth="80px">
                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                    <ItemStyle Width="120px" HorizontalAlign="right" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PtyNum" FilterControlAltText="Filter PtyNum column"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    HeaderText="Pty Num" SortExpression="PtyNum" UniqueName="PtyNum" FilterControlWidth="80px">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    HeaderText="Name" SortExpression="Name" UniqueName="Name" FilterControlWidth="260px">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsViewAPINV" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                        ap.inv_id                                           InvID
	                                    ,inv_pkg.inv_exported(ap.inv_id)	                Exported
	                                    ,inv_pkg.inv_transmitted(ap.inv_id)	                Transmitted
	                                    ,ap.inv_id			                                InvID
	                                    ,ap.inv_num		                                    InvNum
	                                    ,ap.inv_date			                            InvDate
	                                    ,(SELECT sum(aid.amount) FROM  ap_invoice_details	aid  WHERE aid.inv_id=ap.inv_id)			Amount
	                                    ,p.pty_num			                                PtyNum
	                                    ,p.name				                                Name
                                    FROM
	                                    ap_invoices		    ap
	                                    JOIN parties		p ON(p.pty_id=ap.pty_id)	
                                    ORDER BY
	                                    ap.inv_date desc"></asp:SqlDataSource>
                </td>
            </tr>
            <tr align="right">
                <td>
                    <telerik:RadButton ID="rbDetails" runat="server" Text="Details" OnClientClicked="rbDetails_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadWindow runat="server" ID="rwInvDetails" Title="Ap Invoice Details" VisibleStatusbar="false"
            AutoSize="true" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
            OnClientShow="rwInvDetails_OnClientShow" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblInvDetails" runat="server">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgInvDetails" runat="server" CellSpacing="-1" GridLines="None"
                                GroupPanelPosition="Top" Width="830px" AllowSorting="true">
                                <ClientSettings Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="rgInvDetails_OnGridCreated" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="FeeCode" FilterControlAltText="Filter FeeCode column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Code" SortExpression="FeeCode" UniqueName="FeeCode" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Amount"
                                            SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n}">
                                            <HeaderStyle Width="110px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle Width="110px" HorizontalAlign="right" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="PtyNum" FilterControlAltText="Filter PtyNum column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Party Num" SortExpression="PtyNum" UniqueName="PtyNum" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="True" />
                                            <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Pty Name" SortExpression="Name" UniqueName="Name" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GLAccount" FilterControlAltText="Filter GLAccount column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Gl Account" SortExpression="GLAccount" UniqueName="GLAccount" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Group Num" SortExpression="GrpNum" UniqueName="GrpNum" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="PlnNum" FilterControlAltText="Filter PlnNum column"
                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                            HeaderText="Plan Num" SortExpression="PlnNum" UniqueName="PlnNum" FilterControlWidth="75%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsInvoiceDetails" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                            <asp:HiddenField ID="hfInvID" runat="server" />
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
