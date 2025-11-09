<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintPayrollChecks.aspx.vb"
    Inherits="Payroll_PrintPayrollChecks" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPrintPayrollChecks" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPrintPayrollChecks" runat="server" AsyncPostBackTimeout="9000"
            EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintPayrollChecks" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPrintPayrollChecks" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPrintPayrollChecks">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPrintPayrollChecks" LoadingPanelID="ralpPrintPayrollChecks" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPrintPayrollChecks" runat="server">
            <script type="text/javascript" language="javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rgPrintPayrollChecks_OnGridCreated(sender, args) {
                    var decidedHt = 350;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {
                    $find('<%= ralpPrintPayrollChecks.ClientID %>').show('<%= tblPrintPayrollChecks.ClientID %>');
                    PageMethods.UpdateStatus(UpdateStatusSuccess, UpdateStatusFailure);
                    return false;
                }

                function UpdateStatusSuccess(result) {                    
                    if (result.split("|")[0] == "SUCCESS") {
                        var rdfParam = "+P_REP_BATCH_ID=" + result.split("|")[1];
                        var trdxParam = "+P_REP_BATCH_ID=" + result.split("|")[1] + "+P_VIEW_ONLY=N+P_SHOW_DETAILS=N" + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;                        
                        // Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {                                    
                                        PageMethods.RunPayrollCheckBatchReport("PayrollBatchPrintBarcode", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                                    
                                        wsBackStage.GetReportFileName("payroll_batch_print_barcode", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                } 
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {                            
                                wsBackStage.GetReportFileName("payroll_batch_print_barcode", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                            }
                            else {                            
                                PageMethods.RunPayrollCheckBatchReport("PayrollBatchPrintBarcode", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else {
                        $find('<%= ralpPrintPayrollChecks.ClientID %>').hide('<%= tblPrintPayrollChecks.ClientID %>');
                        alert(result.split("|")[1]);
                    }
                }

                function RunReportSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        alert("Payroll/Involuntary Checks generated in a PDF..");
                        $find("<%= rgPrintPayrollChecks.ClientID %>").get_masterTableView().rebind();
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find('<%= ralpPrintPayrollChecks.ClientID %>').hide('<%= tblPrintPayrollChecks.ClientID %>');
                }

                function RunReportFailure(result) {
                    $find('<%= ralpPrintPayrollChecks.ClientID %>').hide('<%= tblPrintPayrollChecks.ClientID %>');
                    alert(result.get_message());
                }

                function UpdateStatusFailure(result) {
                    $find('<%= ralpPrintPayrollChecks.ClientID %>').hide('<%= tblPrintPayrollChecks.ClientID %>');
                    alert(result.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPrintPayrollChecks" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPrintPayrollChecks" runat="server" DataSourceID="sdsPrintPayrollChecks"
                        AllowFilteringByColumn="false" AllowSorting="True" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="1">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgPrintPayrollChecks_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="sdsPrintPayrollChecks" AutoGenerateColumns="False"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="LEGAL_NAME" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter LEGAL_NAME column" HeaderText="Group" SortExpression="LEGAL_NAME"
                                    UniqueName="LEGAL_NAME" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAY_HDR_ID" FilterControlAltText="Filter PAY_HDR_ID column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Payroll Ref#"
                                    SortExpression="PAY_HDR_ID" UniqueName="PAY_HDR_ID" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PRINT_CHECK_STATUS" FilterControlAltText="Filter PRINT_CHECK_STATUS column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    HeaderText="Check Status" SortExpression="PRINT_CHECK_STATUS" UniqueName="PRINT_CHECK_STATUS">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_DATE" FilterControlAltText="Filter CHECK_DATE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    HeaderText="Check Date" SortExpression="CHECK_DATE" UniqueName="CHECK_DATE" DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_COUNT" FilterControlAltText="Filter CHECK_COUNT column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    HeaderText="Checks" SortExpression="CHECK_COUNT" UniqueName="CHECK_COUNT">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ACH_COUNT" FilterControlAltText="Filter ACH_COUNT column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                    HeaderText="ACH" SortExpression="ACH_COUNT" UniqueName="ACH_COUNT">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GARNISH_COUNT" FilterControlAltText="Filter GARNISH_COUNT column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Garnish"
                                    SortExpression="GARNISH_COUNT" UniqueName="GARNISH_COUNT" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAYROLL_TYPE" FilterControlAltText="Filter PAYROLL_TYPE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Payroll Type"
                                    SortExpression="PAYROLL_TYPE" UniqueName="PAYROLL_TYPE" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAY_PERIOD_START_DATE" FilterControlAltText="Filter PAY_PERIOD_START_DATE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Pay Period Start Date"
                                    SortExpression="PAY_PERIOD_START_DATE" UniqueName="PAY_PERIOD_START_DATE" FilterControlWidth="70%"
                                    DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAY_PERIOD_END_DATE" FilterControlAltText="Filter PAY_PERIOD_END_DATE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Pay Period End Date"
                                    SortExpression="PAY_PERIOD_END_DATE" UniqueName="PAY_PERIOD_END_DATE" FilterControlWidth="70%"
                                    DataFormatString="{0:MM-dd-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Grp Num"
                                    SortExpression="GRP_NUM" UniqueName="GRP_NUM" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAYROLL_DESC" FilterControlAltText="Filter PAYROLL_DESC column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Payroll Desc"
                                    SortExpression="PAYROLL_DESC" UniqueName="PAYROLL_DESC" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Q_TXN_DATE" FilterControlAltText="Filter Q_TXN_DATE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="TXN Date"
                                    SortExpression="Q_TXN_DATE" UniqueName="Q_TXN_DATE" FilterControlWidth="70%"
                                    DataType="System.DateTime" DataFormatString="{0:dd-MMM-yyyy}">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsPrintPayrollChecks" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                            vpcpq.legal_name 
                                            , vpcpq.pay_hdr_id 
                                            , vpcpq.payroll_type 
                                            , vpcpq.check_date 
                                            , vpcpq.pay_period_start_date 
                                            , vpcpq.pay_period_end_date 
                                            , trunc(vpcpq.q_txn_date) q_txn_date
                                            , vpcpq.check_count 
                                            , vpcpq.ach_count 
                                            , vpcpq.garnish_count 
                                            , vpcpq.payroll_desc 
                                            , vpcpq.print_check_status 
                                            , vpcpq.grp_num                                                                                 
                                        FROM
                                            vw_payroll_check_print_q vpcpq                                                                                                                                                                                                                      
                                        WHERE
                                            vpcpq.payroll_type IN ( 'SCHEDULED' , 'UNSCHEDULED' ) 
                                            AND vpcpq.print_check_status = 'NEW'
                                        ORDER BY
                                            q_txn_date DESC                                                                          
                                            , vpcpq.check_date DESC                                                                               
                                            , vpcpq.legal_name ASC "></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="left" width="400px">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Print" Width="110px"
                        AutoPostBack="false" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
