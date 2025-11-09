<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFindExportBatch.ascx.vb"
    Inherits="Tools_Payroll_ucFindExportBatch" %>
<telerik:RadAjaxLoadingPanel ID="ralpFindBatches" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbFindBatches" runat="server">
    <script type="text/javascript">
        var sortExpressionsAsSQL, filterExpressionsAsSQL;

        function ucFindExportBatch() {
            //To clear filter expression and filter text box            

            var grid = $find("<%= rgFindBatches.ClientID %>");

            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtBATCH_NAME = $telerik.findElement(filterRow[0], "BATCH_NAME")
            txtBATCH_NAME.value = "";

            var txtBATCH_DATE = $telerik.findElement(filterRow[0], "BATCH_DATE")
            txtBATCH_DATE.value = "";

            var txtEXPORT_DATE = $telerik.findElement(filterRow[0], "EXPORT_DATE")
            txtEXPORT_DATE.value = "";
            $find("<%= rgFindBatches.ClientID %>").get_masterTableView().get_filterExpressions().clear();

            EmptyGrid();
            $find("<%= rwFindBatches.ClientID %>").show();

        }

        function rgFindBatches_OnRowSelected(sender, args) {
            $find("<%= rwFindBatches.ClientID%>").close();
            ucExportBatchReturn(args.get_item()._dataItem.MT_EXP_BCH_ID);
        }

        function EmptyGrid() {
            var rgFindBatches = $find("<%= rgFindBatches.ClientID %>").get_masterTableView();
            rgFindBatches.clearSelectedItems();
            rgFindBatches.set_virtualItemCount(0);
            rgFindBatches.set_dataSource(new Array());
            rgFindBatches.dataBind();

            rgFindBatches_OnGridCreated($find("<%= rgFindBatches.ClientID %>"), '');
            $find("<%= rwFindBatches.ClientID %>").set_height(document.getElementById("<%= tblFindBatches.ClientID %>").clientHeight + 50);
        }

        function rgFindBatches_OnCommand(sender, args) {
            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtBATCH_NAME = $telerik.findElement(filterRow[0], "BATCH_NAME");
            var txtBATCH_DATE = $telerik.findElement(filterRow[0], "BATCH_DATE");
            var txtEXPORT_DATE = $telerik.findElement(filterRow[0], "EXPORT_DATE");

            if (txtBATCH_NAME.value == "" && txtBATCH_DATE.value == "" && txtEXPORT_DATE.value == "")
                EmptyGrid();
            else
                BindBatchGrid(txtBATCH_DATE);
        }

        function BindBatchGrid(txtBATCH_DATE) {
            var sortExpressions = $find("<%= rgFindBatches.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFindBatches.ClientID %>").get_masterTableView().get_filterExpressions();
            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            for (var i = 0; i < $find("<%=rgFindBatches.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgFindBatches.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            $find("<%= ralpFindBatches.ClientID %>").show("<%= rgFindBatches.ClientID %>");
            var masterTableView = $find("<%= rgFindBatches.ClientID %>").get_masterTableView();
            wsPayroll.GetExportBatch(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetExportBatchSuccess, GetExportBatchFailure);
            return false;
        }

        function GetExportBatchSuccess(ExportBatchList) {
            var rgFindBatches = $find("<%= rgFindBatches.ClientID%>").get_masterTableView();
            if (ExportBatchList.length > 0) {
                if (ExportBatchList[0].ErrMsg == "SUCCESS") {
                    rgFindBatches.clearSelectedItems();
                    rgFindBatches.set_virtualItemCount(ExportBatchList[0].RowCount);
                    rgFindBatches.set_dataSource(ExportBatchList);
                    rgFindBatches.dataBind();
                }
                else {
                    alert(ExportBatchList[0].ErrMsg);
                }
            }
            else {
                rgFindBatches.set_dataSource(new Array());
                rgFindBatches.dataBind();
            }

            rgFindBatches_OnGridCreated($find("<%= rgFindBatches.ClientID %>"), '');
            $find("<%= rwFindBatches.ClientID %>").set_height(document.getElementById("<%= tblFindBatches.ClientID %>").clientHeight + 50);

            $find("<%= ralpFindBatches.ClientID %>").hide("<%= rgFindBatches.ClientID %>")
        }

        function GetExportBatchFailure() {
            alert("Problem in Export Batches. Please contact Administrator.");
        }

        function rwFindBatches_OnClientShow(sender, args) {
            rgFindBatches_OnGridCreated($find("<%= rgFindBatches.ClientID %>"), '');
        }

        function rgFindBatches_OnGridCreated(sender, args) {

            var decidedHt = 250;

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
       
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindBatches" runat="server" AutoSize="True" Behaviors="Move,Close"
    DestroyOnClose="true" Modal="True" Title="Find Batches" KeepInScreenBounds="true"
    VisibleStatusbar="false" OnClientShow="rwFindBatches_OnClientShow">
    <ContentTemplate>
        <table id="tblFindBatches" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgFindBatches" runat="server" AllowFilteringByColumn="True"
                        GridLines="None" ResolvedRenderMode="Classic" AutoGenerateColumns="False" AllowMultiRowSelection="false"
                        Width="630px" AllowSorting="true" GroupPanelPosition="Top">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgFindBatches_OnGridCreated" OnRowSelected="rgFindBatches_OnRowSelected"
                                OnCommand="rgFindBatches_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                            DataKeyNames="MT_EXP_BCH_ID" TableLayout="Auto">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="MT_EXP_BCH_ID" FilterControlAltText="Filter MT_EXP_BCH_ID column"
                                    HeaderText="Batch ID" SortExpression="MT_EXP_BCH_ID" UniqueName="MT_EXP_BCH_ID"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" Visible="false"
                                    FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle Width="80px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BATCH_DATE" FilterControlAltText="Filter BATCH_DATE column"
                                    DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    HeaderText="Batch Date" SortExpression="BATCH_DATE" UniqueName="BATCH_DATE" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BATCH_NAME" FilterControlAltText="Filter BATCH_NAME column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Batch Name"
                                    SortExpression="BATCH_NAME" UniqueName="BATCH_NAME" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle Width="200px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="EXPORT_DATE" FilterControlAltText="Filter EXPORT_DATE column"
                                    DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    HeaderText="Export Date" SortExpression="EXPORT_DATE" UniqueName="EXPORT_DATE"
                                    FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle Width="150px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<td>
    <asp:Button ID="btnFindExportBatch" runat="server" Style="display: none;" />
</td>
