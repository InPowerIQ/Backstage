<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewContractProvision.aspx.vb"
    Inherits="PM_ViewContractProvision" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewContractProvision" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewContractProvision" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewContractProvision" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewContractProvision">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewContractProvision" LoadingPanelID="ralpViewContractProvision" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewContractProvision" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                function rgViewContract_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 155;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgViewContract").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgViewContract").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgViewContract_OnGridCreated($find("<%= rgViewContract.ClientID%>"), ' ');
                }
                function PreventBackspaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rgViewContract_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbContProvision.click();
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewContractProvision" runat="server" width="100%" style="table-layout: fixed">
               <tr>
                 <td>
                    <telerik:RadButton ID="rbContProvision" runat="server" Text="Get ContractProvision (F8)">
                    </telerik:RadButton>
                 </td>
               </tr>
               <tr>
                <td>
                    <telerik:RadGrid ID="rgViewContract" runat="server" Width="100%" AllowAutomaticInserts="true"
                        AllowAutomaticDeletes="true" AllowAutomaticUpdates="true" DataSourceID="sdsViewContract"
                        AllowFilteringByColumn="false" AllowSorting="true" AllowPaging="false" OnKeyDown="rgViewContract_OnKeyDown(event);">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgViewContract_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" DataSourceID="sdsViewContract" DataKeyNames=""
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="left" style="width: 85%; white-space: nowrap">
                                            <asp:Label ID="lblViewContract" runat="server" Text="View Contract Provision" />
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 2%; white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                    HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrp_Num" runat="server" Text='<%# Eval("grp_num") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                    HeaderText="Group Name" SortExpression="grp_name" UniqueName="grp_name" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrp_Name" runat="server" Text='<%# Eval("grp_name") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Health_Center_Name" FilterControlAltText="Filter Health_Center_Name column"
                                    HeaderText="Health Center Name" SortExpression="Health_Center_Name" UniqueName="Health_Center_Name"
                                    AutoPostBackOnFilter="false" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblHealth_Center_Name" runat="server" Text='<%# Eval("Health_Center_Name") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Contract_Tier_Type" FilterControlAltText="Filter Contract_Tier_Type column"
                                    HeaderText="Contract Tier Type" SortExpression="Contract_Tier_Type" UniqueName="Contract_Tier_Type"
                                    AutoPostBackOnFilter="false" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblContract_Tier_Type" runat="server" Text='<%# Eval("Contract_Tier_Type") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Contract_Invoicing_Type" FilterControlAltText="Filter Contract_Invoicing_Type column"
                                    HeaderText="Contract Invoicing Type" SortExpression="Contract_Invoicing_Type"
                                    UniqueName="Contract_Invoicing_Type" AutoPostBackOnFilter="false" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblContract_Invoicing_Type" runat="server" Text='<%# Eval("Contract_Invoicing_Type") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Contract_Effective_Date" FilterControlAltText="Filter Contract_Effective_Date column"
                                    HeaderText="Contract Effective Date" SortExpression="Contract_Effective_Date"
                                    UniqueName="Contract_Effective_Date" AutoPostBackOnFilter="false" FilterControlWidth="80%"
                                    CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblContract_Effective_Date" runat="server" Text='<%# Eval("Contract_Effective_Date","{0:MM-dd-yyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Contract_Termination_Date" FilterControlAltText="Filter Contract_Termination_Date column"
                                    HeaderText="Contract Termination Date" SortExpression="Contract_Termination_Date"
                                    UniqueName="Contract_Termination_date" AutoPostBackOnFilter="false" FilterControlWidth="80%"
                                    CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblContractTerminationDate" runat="server" Text='<%# Eval("Contract_Termination_Date","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsViewContract" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                   	g.grp_num                grp_num
                                	, g.name                 grp_name
	                                , hc.hc_name             Health_Center_Name
	                                , pc.tier_type           Contract_Tier_Type
	                                , pc.invoicing_type      Contract_Invoicing_Type
	                                , pc.effective_date      Contract_Effective_Date
	                                , pc.termination_date    Contract_Termination_date                                
                            FROM
                                	groups g
	                                JOIN health_centers hc ON ( g.grp_id = hc.grp_id )
	                                JOIN pm_contracts pc ON ( hc.hc_id = pc.hc_id ) 
                            ORDER BY
	                            pc.effective_date DESC, g.name, hc.hc_name "></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
