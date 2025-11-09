<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EDIVOIReport.aspx.vb" Inherits="PM_EDIVOIReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmVOIReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpVOIReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramVOIReport" runat="server">
            <ClientEvents OnRequestStart="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEDIVOIReport">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEDIVOIReport" LoadingPanelID="ralpVOIReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbBatchUnknownPymt" runat="server">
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

                function OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("lnkCount") >= 0) {
                        args.set_enableAjax(false);
                    }
                    if (args.get_eventTarget().indexOf("lnkExport") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function rgInComplete_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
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
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.70;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rtsVOIReport_OnClientTabSelecting(sender, args) {
                    if ($find("<%= rcbMonth.ClientID %>").get_value() == "" || $find("<%= rtbYear.ClientID%>").get_value() == "") {
                        alert("Please select/enter the Month and Year");
                        args.set_cancel(true);
                    }
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    if ($find("<%= rcbMonth.ClientID%>").get_value() == "" || $find("<%= rtbYear.ClientID%>").get_value() == "") {
                        alert("Please select/enter the Month and Year");
                        args.set_cancel(true);
                    }
                }

                function rbCreateBatch_OnClientClicking(sender, args) {
                    if ($find("<%= rcbMonth.ClientID%>").get_value() == "" || $find("<%= rtbYear.ClientID%>").get_value() == "") {
                        alert("Please select/enter the Month and Year");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgBatch.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select the record(s)");
                        args.set_cancel(true);
                    }
                    else {
                        if (!confirm("Are you sure you want to Create the Batch?")) {
                            args.set_cancel(true);
                        }
                    }
                }

                function lnkCount_OnClientClick(sender, Index) {
                    $find("<%= rgInComplete.ClientID %>").clearSelectedItems();
                    $find("<%= rgInComplete.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function rgReport_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        sender.clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    }
                    if (args.get_commandName() == "Update") {
                        var RowIndex = sender.get_masterTableView().get_editItems()[0];
                        if ($find(sender.get_masterTableView().getCellByColumnUniqueName(RowIndex, "status").children[0].id.replace("_wrapper", "")).get_value() == "SENT") {
                            if ($find(sender.get_masterTableView().getCellByColumnUniqueName(RowIndex, "sent_date").children[0].id.replace("_wrapper", "")).get_selectedDate() == null) {
                                alert("Please enter Sent Date");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function lnkExport_OnClientClick(sender, Index) {
                    $find("<%= rgReport.ClientID %>").clearSelectedItems();
                    $find("<%= rgReport.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbStatus_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() == "NEW") {
                        var rgReport = $find("<%= rgReport.ClientID%>");
                        var RowIndex = rgReport.get_masterTableView().get_editItems()[0];
                        $find(rgReport.get_masterTableView().getCellByColumnUniqueName(RowIndex, "sent_date").children[0].id.replace("_wrapper", "")).set_selectedDate(null);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEDIVOIReport" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblMonth" runat="server" Text="Month "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbMonth" runat="server" Width="70px" EmptyMessage="Select"
                                    SelectedValue='<%# Bind("GL_TYPE") %>' MaxLength="10">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="JAN" Value="JAN" />
                                        <telerik:RadComboBoxItem runat="server" Text="FEB" Value="FEB" />
                                        <telerik:RadComboBoxItem runat="server" Text="MAR" Value="MAR" />
                                        <telerik:RadComboBoxItem runat="server" Text="APR" Value="APR" />
                                        <telerik:RadComboBoxItem runat="server" Text="MAY" Value="MAY" />
                                        <telerik:RadComboBoxItem runat="server" Text="JUN" Value="JUN" />
                                        <telerik:RadComboBoxItem runat="server" Text="JUL" Value="JUL" />
                                        <telerik:RadComboBoxItem runat="server" Text="AUG" Value="AUG" />
                                        <telerik:RadComboBoxItem runat="server" Text="SEP" Value="SEP" />
                                        <telerik:RadComboBoxItem runat="server" Text="OCT" Value="OCT" />
                                        <telerik:RadComboBoxItem runat="server" Text="NOV" Value="NOV" />
                                        <telerik:RadComboBoxItem runat="server" Text="DEC" Value="DEC" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:Label ID="lblYear" runat="server" Text="Year "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbYear" runat="server" Width="50px" MaxLength="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Records" OnClientClicking="rbGetRecord_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsVOIReport" runat="server" SelectedIndex="0" MultiPageID="rmpVOIReport"
                                    OnClientTabSelecting="rtsVOIReport_OnClientTabSelecting" Width="100%">
                                    <Tabs>
                                        <telerik:RadTab Text="Create Batch" Value="CreateBatch" PageViewID="rpvBatch" runat="server"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Incomplete" Value="Incomplete" PageViewID="rpvInComplete" runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Report" Value="Report" PageViewID="rpvReport" runat="server">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpVOIReport" runat="server" SelectedIndex="0" Width="100%">
                                    <telerik:RadPageView ID="rpvBatch" runat="server" Width="100%">
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgBatch" runat="server" CellSpacing="-1" GridLines="None" GroupingSettings-CaseSensitive="false"
                                                        AllowFilteringByColumn="false" AllowSorting="true" Width="60%" AllowAutomaticInserts="false"
                                                        AllowMultiRowSelection="true" AllowAutomaticDeletes="false" AllowAutomaticUpdates="False"
                                                        AutoGenerateColumns="false">
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgInComplete_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                            DataKeyNames="grp_id">
                                                            <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblBatch" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 95%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkClrBatFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkShowBatFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px" align="right">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn>
                                                                    <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num  column"
                                                                    FilterControlWidth="70%" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name  column"
                                                                    HeaderText="Group Name" SortExpression="name" UniqueName="name" AllowFiltering="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="350px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ins_count" FilterControlAltText="Filter ins_count  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" HeaderText="Student Count" SortExpression="ins_count"
                                                                    UniqueName="ins_count">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" ToolTip="Create Batch"
                                                        OnClientClicking="rbCreateBatch_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvInComplete" runat="server" Width="100%">
                                        <table width="100%" style="table-layout: fixed" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgInComplete" runat="server" CellSpacing="-1" GridLines="None"
                                                        GroupingSettings-CaseSensitive="false" AllowFilteringByColumn="false" AllowSorting="true"
                                                        ShowFooter="true" Width="100%" AllowAutomaticInserts="false" AllowAutomaticDeletes="false"
                                                        AllowAutomaticUpdates="False" AutoGenerateColumns="false">
                                                        <ClientSettings>
                                                            <ClientEvents OnGridCreated="rgInComplete_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                            DataKeyNames="grp_id,name,grp_num">
                                                            <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" ShowExportToExcelButton="false"
                                                                RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblIncomp" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 95%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkClrIncompFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkShowIncompFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px" align="right">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <ColumnGroups>
                                                                <telerik:GridColumnGroup HeaderText="Initial Totals" Name="BatchTotals" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true">
                                                                </telerik:GridColumnGroup>
                                                                <telerik:GridColumnGroup HeaderText="Incomplete Totals" Name="IncompleteTotals" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Wrap="false">
                                                                </telerik:GridColumnGroup>
                                                                <telerik:GridColumnGroup HeaderText="Complete Totals" Name="CompleteTotals" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Wrap="false">
                                                                </telerik:GridColumnGroup>
                                                            </ColumnGroups>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name  column"
                                                                    HeaderText="Group Name" SortExpression="name" UniqueName="name" AllowFiltering="true"
                                                                    FooterAggregateFormatString="Groups Count: {0}" Aggregate="Count" FilterControlWidth="70%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FooterStyle-HorizontalAlign="Right"
                                                                    FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Bottom" Font-Bold="True" Wrap="true"
                                                                        Width="300px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ini_no_ins_map" FilterControlAltText="Filter ini_no_ins_map  column"
                                                                    ColumnGroupName="BatchTotals" HeaderText="No Ins Mapping" SortExpression="ini_no_ins_map"
                                                                    Aggregate="Sum" UniqueName="ini_no_ins_map" AllowFiltering="true" FilterControlWidth="60%"
                                                                    FooterAggregateFormatString="{0}" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ini_edi_not_avail" FilterControlAltText="Filter ini_edi_not_avail  column"
                                                                    ColumnGroupName="BatchTotals" HeaderText="EDI Not Available" SortExpression="ini_edi_not_avail"
                                                                    Aggregate="Sum" UniqueName="ini_edi_not_avail" AllowFiltering="true" FilterControlWidth="60%"
                                                                    FooterAggregateFormatString="{0}" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ini_bat_req" FilterControlAltText="Filter ini_bat_req  column"
                                                                    ColumnGroupName="BatchTotals" HeaderText="Batch Requests" SortExpression="ini_bat_req"
                                                                    FooterAggregateFormatString="{0}" Aggregate="Sum" UniqueName="ini_bat_req" AllowFiltering="true"
                                                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn DataField="no_ins_map" FilterControlAltText="Filter no_ins_map  column"
                                                                    FooterAggregateFormatString="{0}" Aggregate="Sum" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true" ColumnGroupName="IncompleteTotals" FilterControlWidth="60%"
                                                                    HeaderText="No Ins Mapping" SortExpression="no_ins_map" UniqueName="no_ins_map"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <ItemTemplate>
                                                                        <asp:LinkButton ID="lnkCount" runat="server" Text='<%#Eval("no_ins_map") %>' ForeColor="Blue"
                                                                            CommandName="ViewExcel" ToolTip="No Insurance Mapping Records"></asp:LinkButton>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="edi_not_avail" FilterControlAltText="Filter edi_not_avail  column"
                                                                    ColumnGroupName="IncompleteTotals" HeaderText="EDI Not Available" SortExpression="edi_not_avail"
                                                                    FooterAggregateFormatString="{0}" Aggregate="Sum" UniqueName="edi_not_avail"
                                                                    AllowFiltering="true" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true" FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="bat_pending" FilterControlAltText="Filter bat_pending  column"
                                                                    ColumnGroupName="IncompleteTotals" HeaderText="Response Pending" SortExpression="bat_pending"
                                                                    FooterAggregateFormatString="{0}" Aggregate="Sum" UniqueName="bat_pending" AllowFiltering="true"
                                                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="edi_incomp" FilterControlAltText="Filter edi_incomp  column"
                                                                    ColumnGroupName="IncompleteTotals" HeaderText="EDI Rejected/Pending" SortExpression="edi_incomp"
                                                                    FooterAggregateFormatString="{0}" Aggregate="Sum" UniqueName="edi_incomp" AllowFiltering="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Bottom" Font-Bold="True" Wrap="true"
                                                                        Width="110px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="batch_complete" FilterControlAltText="Filter batch_complete  column"
                                                                    HeaderText="Batch" SortExpression="batch_complete" FooterAggregateFormatString="{0}"
                                                                    ColumnGroupName="CompleteTotals" Aggregate="Sum" UniqueName="batch_complete"
                                                                    AllowFiltering="true" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true" FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Bottom" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="user_complete" FilterControlAltText="Filter user_complete  column"
                                                                    HeaderText="User" SortExpression="user_complete" FooterAggregateFormatString="{0}"
                                                                    ColumnGroupName="CompleteTotals" Aggregate="Sum" UniqueName="user_complete" AllowFiltering="true"
                                                                    FilterControlWidth="60%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FooterStyle-HorizontalAlign="Right" FooterStyle-Font-Bold="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Bottom" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReport" runat="server" Width="100%">
                                        <table>                                           
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgReport" runat="server" CellSpacing="-1" GridLines="None" GroupingSettings-CaseSensitive="false"
                                                        AllowFilteringByColumn="false" AllowSorting="true" Width="100%" AllowAutomaticInserts="false"
                                                        AllowAutomaticDeletes="false" AllowAutomaticUpdates="False" AutoGenerateColumns="false">
                                                        <ClientSettings>
                                                            <ClientEvents OnGridCreated="rgInComplete_OnGridCreated" OnCommand="rgReport_OnCommand" />
                                                            <Scrolling AllowScroll="true" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                                                            EditMode="InPlace" DataKeyNames="edi_rpt_voi_bat_id,name,grp_num" ClientDataKeyNames="edi_rpt_voi_bat_id">
                                                            <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblReport" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 83%; white-space:nowrap;" align="right">
                                                                             <asp:CheckBox ID="cbShowAll" runat="server"  AutoPostBack="true" OnCheckedChanged="cbShowAll_OnCheckedChanged" />
                                                                        </td>       
                                                                        <td align ="left"  style="white-space: nowrap; width:5%">
                                                                            <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
                                                                        </td>                                                             
                                                                        <td style="width: 5%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkClrRepFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width:5%; white-space: nowrap;" align="right">
                                                                            <asp:LinkButton ID="lnkShowRepFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width:2% " align="right">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num  column"
                                                                    FilterControlWidth="70%" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("grp_num") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name  column"
                                                                    HeaderText="Group Name" SortExpression="name" UniqueName="name" AllowFiltering="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblname" runat="server" Text='<%# Eval("name") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="350px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="ins_count" FilterControlAltText="Filter ins_count  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" HeaderText="Student Count" SortExpression="ins_count"
                                                                    UniqueName="ins_count">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblStuCount" runat="server" Text='<%# Eval("ins_count") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="account_manager" FilterControlAltText="Filter account_manager  column"
                                                                    HeaderText="Account Manager" SortExpression="account_manager" UniqueName="account_manager"
                                                                    AllowFiltering="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAccMng" runat="server" Text='<%# Eval("account_manager") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="350px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditColumn">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status  column"
                                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" HeaderText="Status" SortExpression="status" UniqueName="status">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbStatus" runat="server" Width="70px" EmptyMessage="Select"
                                                                            TabIndex="10" SelectedValue='<%# Bind("status") %>' OnClientSelectedIndexChanged="rcbStatus_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="SENT" Value="SENT" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("status") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbFilStatus" runat="server" Width="70px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbFilStatus_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                            DropDownWidth="50px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="NEW " Value="NEW" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="SENT" Value="SENT" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbTaxableFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbFilStatus_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("status", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="sent_date" FilterControlAltText="Filter sent_date column"
                                                                    HeaderText="Sent Date" SortExpression="sent_date" UniqueName="sent_date" DataType="System.DateTime"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpSentDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("sent_date","{0:MM-dd-yyyy}") %>'>
                                                                            <DateInput ID="diSentDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblBatchDate" runat="server" SkinID="NoBold" Text='<%# Eval("sent_date","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="" UniqueName="Print" AllowFiltering="false">
                                                                    <ItemTemplate>
                                                                        <asp:LinkButton ID="lnkExport" runat="server" ForeColor="#0000ff" Text="Export" ToolTip="Eligibility Report"
                                                                            CommandName="EligReport"></asp:LinkButton>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                                <asp:SqlDataSource ID="sdsBatch" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsInComplete" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsReport" runat="server" ProviderName="System.Data.OracleClient">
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
