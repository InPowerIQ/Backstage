<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchCheckBatch.ascx.vb"
    Inherits="Tools_ucSearchCheckBatch" %>
<telerik:RadWindow ID="rwSerchChkBat" runat="server" Modal="true" Behaviors="Move,Close"
    OnClientClose="rwSerchChkBat_OnClientClose" Title="List of Check Batches" DestroyOnClose="true"
    AutoSize="True" KeepInScreenBounds="true" VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tblChkBatch" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgFndChkBatch" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                        AllowPaging="true" PageSize="15" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="20"
                        PagerStyle-AlwaysVisible="true" Width="800px">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="true" SaveScrollPosition="true" ScrollHeight="150px" UseStaticHeaders="true" />
                            <ClientEvents OnCommand="rgFndChkBatch_OnCommand" OnRowSelected="rgFndChkBatch_OnRowSelected" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" Width="780px" ClientDataKeyNames="chk_bat_id"
                            CommandItemDisplay="None" TableLayout="Auto" DataKeyNames="chk_bat_id" AllowPaging="true">
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    No Records to display.
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                    <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <HeaderStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn UniqueName="BatchId" DataField="chk_bat_id" SortExpression="chk_bat_id"
                                    HeaderText="Batch ID" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Right" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="BatchName" HeaderText="Batch Name" DataField="batch_name"
                                    FilterControlWidth="80%" SortExpression="batch_name" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="BatchStatus" HeaderText="Batch Status" SortExpression="ChkBatStatus"
                                    FilterControlAltText="ChkBatStatus" DataField="ChkBatStatus" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="ProcessThruDate" HeaderText="Process Through Date"
                                    Display="false" SortExpression="process_through_date" DataField="process_through_date"
                                    AutoPostBackOnFilter="true" AndCurrentFilterFunction="EqualTo">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="RecipientType" HeaderText="Recipient Type" SortExpression="recipient_type"
                                    Display="false" DataField="recipient_type" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="MailedFlag" HeaderText="" SortExpression="mailed_flag"
                                    Display="false" DataField="mailed_flag" AndCurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn UniqueName ="CreationDate" HeaderText ="Creation Date" SortExpression ="CreationDate" PickerType ="None"
                                DataField ="CreationDate" CurrentFilterFunction ="EqualTo" DataType ="System.DateTime"  AutoPostBackOnFilter ="true"
                                FilterDateFormat ="MM-dd-yyyy">
                                <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" />
                                <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true"/>
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn UniqueName="CreatedBy" HeaderText="Created By" SortExpression="created_by"
                                    DataField="created_by" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadAjaxLoadingPanel ID="ralpFindChkBatch" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbSearchChkBat" runat="server">
    <script language="javascript" type="text/javascript">

        var sortExpressionsAsSQL, filterExpressionsAsSQL, whereCond = "";

        function rgFndChkBatch_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var rwSerchChkBat = $find("<%=rwSerchChkBat.ClientID%>");

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 5 + "px";
                }
                else {
                    scrollArea.style.height = 150 + "px";
                }
            }
            if (rwSerchChkBat != null) {
                rwSerchChkBat.set_height(document.getElementById("<%= tblChkBatch.ClientID %>").clientHeight + 70 + "px");
            }
        }

        function rgFndChkBatch_OnCommand(sender, args) {
            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtBatchId = $telerik.findElement(filterRow[0], "BatchId");
            var txtBatchName = $telerik.findElement(filterRow[0], "BatchName");
            var txtBatchStatus = $telerik.findElement(filterRow[0], "BatchStatus");
            var txtCreationDate = $telerik.findElement(filterRow[0], "CreationDate");
            var txtCreatedBy = $telerik.findElement(filterRow[0], "CreatedBy");

            if (txtBatchId.value == "" && txtBatchName.value == "" && txtBatchStatus.value == "" && txtCreationDate.value == "" && txtCreatedBy.value == "")
                EmptyGrid();
            else
                BindBatchGrid();
        }
        var pageIndex = "";
        var pageSize = "";
        function BindBatchGrid() {
            var sortExpressions = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            for (var i = 0; i < $find("<%=rgFndChkBatch.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgFndChkBatch.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }
            $find("<%= ralpFindChkBatch.ClientID %>").show("<%= rgFndChkBatch.ClientID %>")
            var masterTableView = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView();
            pageIndex = masterTableView.get_currentPageIndex();
            pageSize = masterTableView.get_pageSize();
            wsMailRoom.GetCheckBatchList(pageIndex,pageSize, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetChkBatchListSuccess, GetChkBatchListFailure);
            return false;
        }

        function GetChkBatchListSuccess(result) {
            var rgFndChkBatch = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView();
            if (result.length > 0) {
                //  if (result[0].ErrMsg == "SUCCESS") {
                rgFndChkBatch.clearSelectedItems();
                rgFndChkBatch.set_virtualItemCount(result[0].RowCount);
                rgFndChkBatch.set_dataSource(result)
                rgFndChkBatch.dataBind();

                //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                var grid = $find("<%= rgFndChkBatch.ClientID %>");
                var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                for (var i = 0; i < altRow.length; i++) {
                    altRow[i].style.background = "#E0E0E0";
                }

                if ($find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                    var Height = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_element().clientHeight + 100;
                    $find("<%= rgFndChkBatch.ClientID %>").get_element().style.height = Height + "px";
                    $find("<%= rgFndChkBatch.ClientID %>").repaint();
                }
                else if ($find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                    $find("<%= rgFndChkBatch.ClientID %>").get_element().style.height = "400" + "px";
                    $find("<%= rgFndChkBatch.ClientID %>").repaint();
                }
                else if ($find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                    $find("<%= rgFndChkBatch.ClientID %>").get_element().style.height = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_element().clientHeight + 100 + "px";
                    $find("<%= rgFndChkBatch.ClientID %>").repaint();
                }
                //}
                else {
                    alert(result[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= rwSerchChkBat.ClientID %>").set_height(document.getElementById("<%= tblChkBatch.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwSerchChkBat.ClientID %>").set_width(document.getElementById("<%= rgFndChkBatch.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindChkBatch.ClientID %>").hide("<%= rgFndChkBatch.ClientID %>");
        }

        function GetChkBatchListFailure(result) {
            alert(result);
        }

        function EmptyGrid() {
            var rgFndChkBatch = $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView();
            rgFndChkBatch.clearSelectedItems();
            rgFndChkBatch.set_virtualItemCount(0);
            rgFndChkBatch.set_dataSource(new Array());
            rgFndChkBatch.dataBind();
            $find("<%= rgFndChkBatch.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            $find("<%= rgFndChkBatch.ClientID %>").get_element().style.height = "120" + "px";
            $find("<%= rgFndChkBatch.ClientID %>").repaint();
            $find("<%= rwSerchChkBat.ClientID %>").set_height(document.getElementById("<%= tblChkBatch.ClientID %>").clientHeight + 50 + "px");
        }

        function rgFndChkBatch_OnRowSelected(sender, args) {
            $find("<%= rwSerchChkBat.ClientID %>").close();
            var chk_bat_id = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("chk_bat_id");
            ucSearchChkBatch(chk_bat_id);
        }

        function rwSerchChkBat_OnClientClose(sender, args) {
            $find("<%= ralpFindChkBatch.ClientID %>").hide("<%= rgFndChkBatch.ClientID %>");
        }

        function ucSearchCheckBatch() {
            var grid = $find("<%= rgFndChkBatch.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtBatchId = $telerik.findElement(filterRow[0], "BatchId")           
            txtBatchId.value = "";
            var txtBatchName = $telerik.findElement(filterRow[0], "BatchName")
            txtBatchName.value = "";
            var txtBatchStatus = $telerik.findElement(filterRow[0], "BatchStatus")
            txtBatchStatus.value = "";
            var txtCreationDate = $telerik.findElement(filterRow[0], "CreationDate")
            txtCreationDate.value = "";
            var txtCreatedBy = $telerik.findElement(filterRow[0], "CreatedBy")
            txtCreatedBy.value = "";

            EmptyGrid();
            $find("<%= rwSerchChkBat.ClientID %>").show();
            txtBatchId.focus();
        }

    </script>
</telerik:RadScriptBlock>
