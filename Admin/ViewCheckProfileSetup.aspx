<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewCheckProfileSetup.aspx.vb"
    Inherits="Admin_ViewCheckProfileSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmViewCheckProfileSetup" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="lpViewCheckProfileSetup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewCheckProfileSetup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewCheckProfileSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewCheckProfileSetup" LoadingPanelID="lpViewCheckProfileSetup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewCheckProfileSetup" runat="server">
            <script language="javascript" type="text/javascript">
                function rgViewCheckProfileSetup_OnGridCreated(sender, args) {
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }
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
                    var otherCtrlHt = 160;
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

                window.onresize = function () {
                    rgViewCheckProfileSetup_OnGridCreated($find("<%= rgViewCheckProfileSetup.ClientID%>"), ' ');
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewCheckProfileSetup" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgViewCheckProfileSetup" runat="server" DataSourceID="edsViewCheckProfileSetup"
                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="true" Width="100%" AutoGenerateColumns="False">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgViewCheckProfileSetup_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="edsViewCheckProfileSetup" DataKeyNames="CHK_PRO_ID">
                            <CommandItemSettings RefreshText="" />
                             <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return imgAddRecord_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Check Profiles Setup" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="PAYROLL_SERVICE" FilterControlAltText="Filter PAYROLL_SERVICE column"
                                    FilterControlWidth="70%" HeaderText="Service" SortExpression="PAYROLL_SERVICE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" UniqueName="PAYROLL_SERVICE">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaySevice" runat="server" Text='<%# Eval("PAYROLL_SERVICE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="USE_CLIENT_BANK_FLAG" FilterControlAltText="Filter USE_CLIENT_BANK_FLAG column"
                                    HeaderText="Check Printing from Client Account ?" SortExpression="USE_CLIENT_BANK_FLAG"
                                    AllowFiltering="false" UniqueName="USE_CLIENT_BANK_FLAG">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkUseClientBankFlag" runat="server" Checked='<%# IIF(Eval("USE_CLIENT_BANK_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="220px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS1.BNK_ACC_CODE" FilterControlWidth="70%"
                                    FilterControlAltText="Filter BANK_ACCOUNTS1.BNK_ACC_CODE column" HeaderText="Payroll"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" SortExpression="BANK_ACCOUNTS1.BNK_ACC_CODE"
                                    UniqueName="BANK_ACCOUNTS1.BNK_ACC_CODE">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayroll" runat="server" Text='<%# Eval("BANK_ACCOUNTS1.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS3.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS3.BNK_ACC_CODE column"
                                    HeaderText="Invol Ded" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS3.BNK_ACC_CODE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS3.BNK_ACC_CODE">
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvolDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS3.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS2.BNK_ACC_CODE column"
                                    HeaderText="Vendor" SortExpression="BANK_ACCOUNTS2.BNK_ACC_CODE" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS2.BNK_ACC_CODE">
                                    <ItemTemplate>
                                        <asp:Label ID="lblVendor" runat="server" Text='<%# Eval("BANK_ACCOUNTS2.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                    HeaderText="Other Ded" FilterControlWidth="70%" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" UniqueName="BANK_ACCOUNTS.BNK_ACC_CODE">
                                    <ItemTemplate>
                                        <asp:Label ID="lblOtherDed" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsViewCheckProfileSetup" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="CHECK_PROFILES"
                        Include="BANK_ACCOUNTS1,BANK_ACCOUNTS2,BANK_ACCOUNTS3,BANK_ACCOUNTS">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsBankAccounts" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="BANK_ACCOUNTS"
                        OrderBy="it.BNK_ACC_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
