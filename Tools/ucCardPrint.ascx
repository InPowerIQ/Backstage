<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCardPrint.ascx.vb"
    Inherits="Tools_ucCardPrint" %>
<telerik:RadAjaxLoadingPanel ID="ralpCardBatches" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbCardsPrint" runat="server">
    <script type="text/javascript">
        var sortExpressionsAsSQL, filterExpressionsAsSQL;

        function ucCardPrint() {
            //To clear filter expression and filter text box 
            var grid = $find("<%= rgCardBatches.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtCRD_BAT_ID = $telerik.findElement(filterRow[0], "CRD_BAT_ID")
            txtCRD_BAT_ID.value = "";

            var txtDESCRIPTION = $telerik.findElement(filterRow[0], "DESCRIPTION")
            txtDESCRIPTION.value = "";

            var txtCREATED_BY = $telerik.findElement(filterRow[0], "CREATED_BY")
            txtCREATED_BY.value = "";

            var txtSTATUS = $telerik.findElement(filterRow[0], "STATUS")
            txtSTATUS.value = "";

            var rgCardBatches = $find("<%= rgCardBatches.ClientID %>");
            rgCardBatches.get_masterTableView().set_currentPageIndex(0, true);
            rgCardBatches.clearSelectedItems();
            rgCardBatches.get_masterTableView().get_sortExpressions().clear();
            rgCardBatches.get_masterTableView().get_filterExpressions().clear();
            $find("<%= ralpCardBatches.ClientID %>").show("<%= tblCardsPrint.ClientID %>");
            BindBatchGrid();
        }

        function rgCardBatches_OnRowSelected(sender, args) {
            ucCardPrintReturn(args.get_item()._dataItem.CRD_BAT_ID);
            $find("<%= rwCardBatches.ClientID%>").close();

        }

        function BindBatchGrid() {
            var sortExpressions = $find("<%= rgCardBatches.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgCardBatches.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            $find("<%= ralpCardBatches.ClientID %>").show("<%= tblCardsPrint.ClientID %>");
            pageIndex = $find("<%= rgCardBatches.ClientID %>").get_masterTableView().get_currentPageIndex();
            wsCards.GetCardBatches(pageIndex, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetBatchSuccess, GetBatchFailure);
            return false;
        }

        var pageIndex = "";
        function rgCardBatches_OnCommand(sender, args) {
            args.set_cancel(true);
            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtCRD_BAT_ID = $telerik.findElement(filterRow[0], "CRD_BAT_ID");
            var txtDESCRIPTION = $telerik.findElement(filterRow[0], "DESCRIPTION");
            var txtCREATED_BY = $telerik.findElement(filterRow[0], "CREATED_BY");
            var txtSTATUS = $telerik.findElement(filterRow[0], "STATUS");

            BindBatchGrid();
        }

        function GetBatchSuccess(CardBatchesList) {
            var rgCardBatches = $find("<%= rgCardBatches.ClientID%>").get_masterTableView();
            if (CardBatchesList.length > 0) {
                if (CardBatchesList[0].ErrMsg == "SUCCESS") {
                    rgCardBatches.set_virtualItemCount(CardBatchesList[0].RowCount);
                    rgCardBatches.set_dataSource(CardBatchesList);
                    rgCardBatches.dataBind();
                }
                else {
                    alert(CardBatchesList[0].ErrMsg);
                }
            }
            else {
                rgCardBatches.set_virtualItemCount(0);
                rgCardBatches.set_dataSource(new Array());
                rgCardBatches.dataBind();

            }
            $find("<%= rwCardBatches.ClientID %>").show();
            rgCardBatches_OnGridCreated($find("<%= rgCardBatches.ClientID %>"), '');
            $find("<%= rwCardBatches.ClientID %>").set_height(document.getElementById("<%= tblCardsPrint.ClientID %>").clientHeight + 50);

            $find("<%= ralpCardBatches.ClientID %>").hide("<%= tblCardsPrint.ClientID %>")
        }

        function GetBatchFailure() {
            alert("Problem in Cards. Please contact Administrator.");
        }

        function rwCardBatches_OnClientShow(sender, args) {
            rgCardBatches_OnGridCreated($find("<%= rgCardBatches.ClientID %>"), '');
        }

        function rgCardBatches_OnGridCreated(sender, args) {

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
<telerik:RadWindow ID="rwCardBatches" runat="server" AutoSize="True" Behaviors="Move,Close"
    DestroyOnClose="true" Modal="True" Title="Card Batches" KeepInScreenBounds="true"
    VisibleStatusbar="false" OnClientShow="rwCardBatches_OnClientShow">
    <ContentTemplate>
        <table id="tblCardsPrint" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgCardBatches" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" AllowFilteringByColumn="True"
                        Width="750px" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="50"
                        PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgCardBatches_OnGridCreated" OnRowSelected="rgCardBatches_OnRowSelected"
                                OnCommand="rgCardBatches_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                            TableLayout="Auto">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Center">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="CRD_BAT_ID" HeaderText="Crd Bat id" SortExpression="CRD_BAT_ID"
                                    FilterControlAltText="Filter CRD_BAT_ID column" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    UniqueName="CRD_BAT_ID" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle Width="700px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DESCRIPTION" HeaderText="Description" SortExpression="DESCRIPTION"
                                    FilterControlAltText="Filter DESCRIPTION column" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                        Wrap="false" />
                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CREATED_BY" HeaderText="Created By" SortExpression="CREATED_BY"
                                    FilterControlAltText="Filter CREATED_BY column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="CREATED_BY" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%"
                                    HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
