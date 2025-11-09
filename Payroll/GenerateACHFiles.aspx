<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateACHFiles.aspx.vb"
    Inherits="Payroll_GenerateACHFiles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formGenACHFiles" runat="server">
    <telerik:RadScriptManager ID="rsmGenACHFiles" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbgenerateACH" runat="server">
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

            function rgACHTotal_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (sender.get_id() == "rgACHTotal") {
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                    if ($find("rgACHTotal").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgACHTotal").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgACHDetails_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (sender.get_id() == "rgACHDetails") {
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "140px";
                    }
                    if ($find("rgACHDetails").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgACHDetails").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function OnRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("ExportToExcelButton") >= 0)
                    args.set_enableAjax(false);
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateACH" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGenerateACH" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGenerateACHFiles">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateACHFiles" LoadingPanelID="ralpGenerateACH" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblGenerateACHFiles" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgACHTotal" runat="server" Width="80%" AllowFilteringByColumn="false"
                        DataSourceID="sdsACHTotal" AllowSorting="true">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgACHTotal_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" DataSourceID="sdsACHTotal" DataKeyNames="ach_entity_id, ach_origin_id, ach_origin_name"
                            AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="ach_entity_id" HeaderText="ACH Entity ID" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="5%" ItemStyle-Width="5%"
                                    HeaderStyle-Font-Bold="true" Visible="false" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_entity_code" HeaderText="ACH Entity" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_origin_name" HeaderText="Origin Name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="30%" ItemStyle-Width="30%"
                                    FilterControlWidth="80%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_origin_id" HeaderText="Origin ID" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="10%" ItemStyle-Width="10%"
                                    FilterControlWidth="50%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="db_amount" HeaderText="Debit Total" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" DataFormatString="{0:n2}"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cr_amount" HeaderText="Credit Total" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" DataFormatString="{0:n2}"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsACHTotal" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td align="right" style="width: 70%">
                                <telerik:RadButton ID="rbGenerateACH" runat="server" Text="Generate ACH Files">
                                </telerik:RadButton>
                            </td>
                            <td style="width: 30%">
                                <telerik:RadButton ID="rbGeneratePOS" runat="server" Text="Generate POS Files">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblACHDetails" runat="server" Text="ACH Details"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgACHDetails" runat="server" Width="100%" DataSourceID="sdsACHDetails"
                        AllowSorting="true">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="rgACHDetails_OnGridCreated" />
                        </ClientSettings>
                        <ExportSettings OpenInNewWindow="true" ExportOnlyData="true">
                            <Excel Format="Xlsx" />
                        </ExportSettings>
                        <MasterTableView Width="100%" DataSourceID="sdsACHDetails" AutoGenerateColumns="false"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <div>
                                    <table id="tblACHCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td align="right">
                                                <asp:ImageButton ID="ExportToExcelButton" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                    CommandName="ExportToExcel" ToolTip="Export to Excel" />
                                            </td>
                                            <td align="right" width="2%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </div>
                            </CommandItemTemplate>
                            <CommandItemSettings ShowAddNewRecordButton="false" ShowExportToExcelButton="false"
                                ShowRefreshButton="false" />
                            <Columns>
                                <telerik:GridBoundColumn DataField="pay_hdr_id" HeaderText="Ref." HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" UniqueName="refno" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="500px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Invoice" HeaderText="Invoice" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" DataFormatString="{0:n2}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DirectDeposit" HeaderText="Direct Deposit" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" DataFormatString="{0:n2}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INVOLUNTARY" HeaderText="Involuntary" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" DataFormatString="{0:n2}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="OTHERS" HeaderText="Others" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px" DataFormatString="{0:n2}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="check_date" HeaderText="Check Date" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" DataFormatString="{0:MM-dd-yyyy}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="draft_date" HeaderText="Draft Date" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" DataFormatString="{0:MM-dd-yyyy}" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="payroll_type" HeaderText="Type" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="legal_name" HeaderText="Client" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                    ItemStyle-Width="200px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsACHDetails" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                        t.pay_hdr_id
	                                        , t.DirectDeposit
	                                        , t.Invoice
	                                        , t.INVOLUNTARY
	                                        , t.OTHERS
	                                        , cpi.legal_name
	                                        , (SELECT g.grp_num FROM groups g WHERE g.grp_id = cpi.grp_id) grp_num
	                                        , pt.check_date
	                                        , ph.draft_date
	                                        , ph.payroll_type
                                        FROM
                                            (
	                                            SELECT * FROM
	                                                        (
		                                                        SELECT
			                                                        pay_hdr_id
			                                                        , ach_txn_type as ach_txn_type
			                                                        , amount
			                                                        , grouping_multiply_factor
		                                                        FROM
			                                                        vw_ach_file_txns                vaf
		                                                        WHERE
			                                                        ach_entity_id = :P_ACH_ENTITY_ID
			                                                        AND ach_origin_id = :P_ACH_ORIGIN_ID
			                                                        AND ach_origin_name = :P_ACH_ORIGIN_NAME
			                                                        AND vaf.pay_hdr_id IS NOT NULL
	                                                        )
	                                            PIVOT
	                                                (
		                                                SUM(CASE
			                                                WHEN grouping_multiply_factor * SIGN(amount) = 1 THEN ABS(amount)
			                                                    END) 
		                                                FOR ach_txn_type IN ( 'EE_DD' as DirectDeposit,'INVOICE' as Invoice, 'INVOLUNTARY' as INVOLUNTARY, 'OTHERS' as OTHERS)
	                                                )
                                                )	t
	                                            JOIN payroll_hdrs		ph	ON (ph.pay_hdr_id = t.pay_hdr_id)
	                                            JOIN payroll_txns		pt	ON (pt.pay_txn_id = ph.pay_txn_id)
	                                            JOIN client_payroll_info	cpi	ON (cpi.client_pay_info_id = pt.client_pay_info_id)
                                        ORDER BY
	                                            pay_hdr_id">
                        <SelectParameters>
                            <asp:Parameter Name="P_ACH_ENTITY_ID" Type="Int32" DefaultValue="0" />
                            <asp:Parameter Name="P_ACH_ORIGIN_ID" Type="Int32" DefaultValue="0" />
                            <asp:Parameter Name="P_ACH_ORIGIN_NAME" Type="String" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
