<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollYearEndJobs.aspx.vb"
    Inherits="Payroll_PayrollYearEndJobs" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="formYearEndJobs" runat="server">
    <telerik:RadScriptManager ID="rsmEMPHRInfo" runat="server" EnablePageMethods="true">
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
        <telerik:RadAjaxLoadingPanel ID="ralpPaySchedules" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPaySchedules" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSchedules">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSchedules" LoadingPanelID="ralpPaySchedules" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rscSchedule" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function PayrollYearEnd_OnClientClicking(sender, args) {
                    var rtbYear = $find("<%= rtbYear.ClientID %>");
                    if (rtbYear.get_value() == "") {
                        alert("Please select a Payroll Year");
                        args.set_cancel(true);
                    }
                }

                function rgSchedules_OnGridCreated(sender, args) {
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
                    var decideHt = browserWinHeight - 100;
                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgSchedules.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgSchedules.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
                         
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSchedules" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Label ID="lblYear" runat="server" Text="Year"></asp:Label>
                    <telerik:RadTextBox ID="rtbYear" runat="server" EnabledStyle-HorizontalAlign="Right"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="1" Width="50px">
                    </telerik:RadTextBox>
                    <telerik:RadButton ID="rbPayPeriods" runat="server" TabIndex="2" Text="Get Payroll Periods"
                        OnClientClicking="PayrollYearEnd_OnClientClicking" ToolTip="Enter value for Get Payroll Periods">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgSchedules" runat="server" Width="100%" AllowMultiRowSelection="true"
                        AllowFilteringByColumn="false" DataSourceID="sdsPaySchedules" AllowSorting="true">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                            <ClientEvents OnGridCreated="rgSchedules_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_PRC_ID" DataSourceID="sdsPaySchedules"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    There are no records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px; white-space: nowrap">
                                            <asp:Label ID="lblPayYrEndJob" runat="server" Text="Payroll Year End Jobs" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPayYrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPayYrShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" FilterControlAltText="Filter grp_num column"
                                    SortExpression="grp_num" UniqueName="grp_num" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="100px" ItemStyle-Width="100px"
                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="prc_code" HeaderText="Cycle" FilterControlAltText="Filter prc_code column"
                                    SortExpression="prc_code" UniqueName="prc_code" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="payroll_name" HeaderText="Payroll Name" FilterControlAltText="Filter payroll_name column"
                                    SortExpression="payroll_name" UniqueName="payroll_name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="days_to_process" HeaderText="Days To Process"
                                    FilterControlAltText="Filter days_to_process column" SortExpression="days_to_process"
                                    UniqueName="days_to_process" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Right"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="system_check_date" HeaderText="System Check Date"
                                    FilterControlAltText="Filter system_check_date column" SortExpression="system_check_date"
                                    UniqueName="system_check_date" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="days_to_debit" HeaderText="Days To Debit" FilterControlAltText="Filter days_to_debit column"
                                    SortExpression="days_to_debit" UniqueName="days_to_debit" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="period_start_date" HeaderText="Period Start Date"
                                    FilterControlAltText="Filter period_start_date column" SortExpression="period_start_date"
                                    UniqueName="period_start_date" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="period_end_date" HeaderText="Period End Date"
                                    FilterControlAltText="Filter period_end_date column" SortExpression="period_end_date"
                                    UniqueName="period_end_date" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="total_pay_periods" HeaderText="Periods Per Year"
                                    FilterControlAltText="Filter total_pay_periods column" SortExpression="total_pay_periods"
                                    UniqueName="total_pay_periods" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Right"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pay_period_number_mtd" HeaderText="Pay Period MTD"
                                    FilterControlAltText="Filter pay_period_number_mtd column" SortExpression="pay_period_number_mtd"
                                    UniqueName="pay_period_number_mtd" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Right"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pay_period_number_ytd" HeaderText="Pay Period YTD"
                                    FilterControlAltText="Filter pay_period_number_ytd column" SortExpression="pay_period_number_ytd"
                                    UniqueName="pay_period_number_ytd" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Right"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsPaySchedules" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                            grp_num
                            , prc_code
                            , payroll_name
                            , days_to_process
                            , system_check_date
                            , days_to_debit
                            , period_start_date
                            , period_end_date
                            , total_pay_periods
                            , pay_period_number_mtd
                            , pay_period_number_ytd
                            , CLIENT_PRC_ID
                        FROM
                            client_batch_pay_sch_view
                        WHERE
                            payroll_year = :P_PAYROLL_YEAR
                        ORDER BY
                            grp_num">
                        <SelectParameters>
                            <asp:Parameter Name="P_PAYROLL_YEAR" DbType="Int32" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbGenerateSch" runat="server" Text="Generate Schedule" OnClientClicking="PayrollYearEnd_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
