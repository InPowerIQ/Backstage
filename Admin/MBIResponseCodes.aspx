<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MBIResponseCodes.aspx.vb"
    Inherits="Admin_MBIResponseCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmMBIResponseCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMBIResponseCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampMBIResponseCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgMBIResponseCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgMBIResponseCodes" LoadingPanelID="ralpMBIResponseCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClsDesig" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (500 > dataHeight) {

                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (500 * 0.67) + "px";
                    }
                }
                      
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadGrid ID="rgMBIResponseCodes" runat="server" AllowFilteringByColumn="false"
            AllowSorting="True" CellSpacing="0" DataSourceID="edsMBIResponseCodes" GridLines="None"
            Width="100%">
            <ClientSettings>
                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                <ClientEvents OnGridCreated="GridCreated" />
                <Selecting AllowRowSelect ="true" />
            </ClientSettings>
            <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" DataKeyNames="MBI_RESP_ID"
                DataSourceID="edsMBIResponseCodes" CommandItemDisplay ="Top">
                <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                <CommandItemTemplate>
                    <table width="100%">
                        <tr>
                            <td>
                                <td align="right" width="95%" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap;" width="95%">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                        </tr>
                    </table>
                </CommandItemTemplate>
                <Columns>
                    <telerik:GridBoundColumn DataField="MBI_RESP_CODE" DataType="System.Int32" FilterControlAltText="Filter MBI_RESP_CODE column"
                        HeaderText="Response" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                        FilterControlWidth="60%" SortExpression="MBI_RESP_CODE" UniqueName="MBI_RESP_CODE">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                        HeaderText="Description" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                        FilterControlWidth="80%" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="40%" />
                        <ItemStyle VerticalAlign="Top" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                        HeaderText="Comment" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                        FilterControlWidth="90%" SortExpression="COMMENTS" UniqueName="COMMENTS">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60%" />
                        <ItemStyle VerticalAlign="Top" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                        HeaderText="Notes" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                        FilterControlWidth="90%" SortExpression="NOTES" UniqueName="NOTES">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60%" />
                        <ItemStyle VerticalAlign="Top" />
                    </telerik:GridBoundColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid>
        <asp:EntityDataSource ID="edsMBIResponseCodes" runat="server" ConnectionString="name=AdminFlexEntities"
            DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="MBI_RESPONSE_CODES" OrderBy="it.MBI_RESP_CODE">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
