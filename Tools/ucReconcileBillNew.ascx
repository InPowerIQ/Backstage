<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReconcileBillNew.ascx.vb"
    Inherits="Tools_ucReconcileBillNew" %>
<telerik:RadAjaxLoadingPanel ID="ralpFindReconcileGrp" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbReconcileBill" runat="server">
    <script type="text/javascript">

        var sortExpressionsAsSQL, filterExpressionsAsSQL, whereCond = "";

        function ucSearchReconGroupResult() {
            //  $find("<%= ralpFindReconcileGrp.ClientID %>").show("<%= tblReconGroup.ClientID %>");
            var rcbAllStatus = $find("<%= rcbAllStatus.ClientID %>").findItemByValue("All").select();
            $find("<%= rwFindReconGroup.ClientID %>").show();
            var grid = $find("<%= rgReconcileGroup.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtName = $telerik.findElement(filterRow[0], "Name")
            txtName.value = "";
            var txtGrpNum = $telerik.findElement(filterRow[0], "GrpNum")
            txtGrpNum.value = "";
            var txtECSBillDate = $telerik.findElement(filterRow[0], "EcsBilDate")
            txtECSBillDate.value = "";
            var txtStatus = $telerik.findElement(filterRow[0], "Status")
            txtStatus.value = "";
            var txtAuditFlag = $telerik.findElement(filterRow[0], "Audit")
            txtAuditFlag.value = "";
            var txtCarBillDate = $telerik.findElement(filterRow[0], "CarBildate")
            txtCarBillDate.value = "";
            var txtCarBillNum = $telerik.findElement(filterRow[0], "CarBilNum")
            txtCarBillNum.value = "";
            var txtCarBillAmt = $telerik.findElement(filterRow[0], "CarBilAmt")
            txtCarBillAmt.value = "";
            var txtCarrier = $telerik.findElement(filterRow[0], "Carrier")
            txtCarrier.value = "";
            //            EmptyGrid();            
            BindReconGroup();


            //$find("<%= ralpFindReconcileGrp.ClientID %>").hide("<%= tblReconGroup.ClientID %>");

        }

        function EmptyGrid() {
            var rgGeographicFactor = $find("<%= rgReconcileGroup.ClientID%>").get_masterTableView();
            rgGeographicFactor.set_virtualItemCount(0);
            rgGeographicFactor.set_dataSource(new Array());
            rgGeographicFactor.dataBind();

            var scrollArea = $find("<%= rgReconcileGroup.ClientID %>").GridDataDiv;
            scrollArea.style.height = "40px"
        }

        function rgReconcileGroup_OnRowSelected(sender, args) {
            $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            ucSearchReconGroupReturn(args.get_item()._dataItem.GrpNum, args.get_item()._dataItem.GrpID, args.get_item()._dataItem.BillRecHdrID, args.get_item()._dataItem.Name, args.get_item()._dataItem.ECSBillDate, args.get_item()._dataItem.Status, args.get_item()._dataItem.AuditFlag, args.get_item()._dataItem.CarBillDate, args.get_item()._dataItem.CarBillNum, args.get_item()._dataItem.CarBillAmt, args.get_item()._dataItem.Carrier, args.get_item()._dataItem.CarPtyID, args.get_item()._dataItem.AddID, args.get_item()._dataItem.CarRefNo, args.get_item()._dataItem.AudFlag, args.get_item()._dataItem.PayAmtType, args.get_item()._dataItem.CarPayID, "GRIDSEL");
            $find("<%= rwFindReconGroup.ClientID %>").close();
        }

        function rwFindReconGroup_OnClientClose(sender, args) {
            $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_filterExpressions().clear();
        }

        function BindReconGroup() {
            $find("<%= ralpFindReconcileGrp.ClientID %>").show("<%= tblReconGroup.ClientID %>");
            var sortExpressions = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_filterExpressions();
            var rcbAllStatus = $find("<%= rcbAllStatus.ClientID %>").get_value();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();
            for (var i = 0; i < $find("<%=rgReconcileGroup.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgReconcileGroup.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            pageIndex = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_currentPageIndex();
            pageSize = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView().get_pageSize();
            var masterTableView = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView();

            PageMethods.GetReconcileGroup(rcbAllStatus, pageIndex, pageSize, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetGrpListSuccess, GetGrpListFailure);


            return false;
        }

        var pageIndex = "";
        var pageSize = "";

        function rgReconcileGroup_OnCommand(sender, args) {
            args.set_cancel(true);
            BindReconGroup();
        }

        function rgReconcileGroup_OnGridCreated(sender, args) {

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

        function GetGrpListSuccess(grpList) {
            var rgReconcileGroup = $find("<%= rgReconcileGroup.ClientID %>").get_masterTableView();
            if (grpList.length > 0) {
                if (grpList[0].ErrMsg == "SUCCESS") {
                    rgReconcileGroup.set_virtualItemCount(grpList[0].RowCount);
                    rgReconcileGroup.set_dataSource(grpList)
                    rgReconcileGroup.dataBind();

                }
                else {
                    alert(grpList[0].ErrMsg);
                }
            }
            else {
                rgReconcileGroup.set_virtualItemCount(0);
                rgReconcileGroup.set_dataSource(new Array());
                rgReconcileGroup.dataBind();
            }

            rgReconcileGroup_OnGridCreated($find("<%= rgReconcileGroup.ClientID %>"), '');
            $find("<%= rwFindReconGroup.ClientID %>").set_height(document.getElementById("<%= tblReconGroup.ClientID %>").clientHeight + 50);
            $find("<%= ralpFindReconcileGrp.ClientID %>").hide("<%= tblReconGroup.ClientID %>");
        }

        function GetGrpListFailure(result) {
            alert(result.get_message());
            $find("<%= ralpFindReconcileGrp.ClientID %>").hide("<%= tblReconGroup.ClientID %>");
        }

        function rcbAllStatus_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbAllStatus_OnClientSelectedIndexChanged(sender, args) {
            BindReconGroup()
        }

    </script>
</telerik:RadScriptBlock>
<div id="divFindReconGroup" runat="server">
    <telerik:RadWindow ID="rwFindReconGroup" runat="server" AutoSize="True" Behaviors="Move,Close"
        DestroyOnClose="true" Modal="True" Title="Bill Reconciliation Records" KeepInScreenBounds="true"
        VisibleStatusbar="false" OnClientClose ="rwFindReconGroup_OnClientClose">
        <ContentTemplate>
            <table id="tblReconGroup" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblAllStatus" runat="server" Text="Status"></asp:Label>
                        <telerik:RadComboBox ID="rcbAllStatus" runat="server" Width="110px" MarkFirstMatch="true"
                            Filter="StartsWith" OnClientKeyPressing="rcbAllStatus_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                            OnClientSelectedIndexChanged="rcbAllStatus_OnClientSelectedIndexChanged">
                            <Items>
                                <telerik:RadComboBoxItem Value="All" Text="All" />
                                <telerik:RadComboBoxItem Value="NEW" Text="NEW" />
                                <telerik:RadComboBoxItem Value="RECONCILED" Text="RECONCILED" />
                                <telerik:RadComboBoxItem Value="APPROVED" Text="APPROVED" />
                                <telerik:RadComboBoxItem Value="PAID" Text="PAID" />
                                <telerik:RadComboBoxItem Value="CANCEL" Text="CANCEL" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <telerik:RadGrid ID="rgReconcileGroup" runat="server" AllowFilteringByColumn="true"
                            AllowSorting="true" AutoGenerateColumns="false" Width="820px" AllowMultiRowSelection="false"
                            PagerStyle-AlwaysVisible="true" AllowPaging="true" PageSize="50" PagerStyle-Mode="NumericPages"
                            PagerStyle-PageButtonCount="10">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgReconcileGroup_OnGridCreated" OnCommand="rgReconcileGroup_OnCommand"
                                    OnRowSelected="rgReconcileGroup_OnRowSelected" />
                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="True" FrozenColumnsCount="0" />
                            </ClientSettings>
                            <MasterTableView AllowMultiColumnSorting="true" TableLayout="Auto" Width="800px"
                                ClientDataKeyNames="bil_rec_hdr_id">
                                <NoRecordsTemplate>
                                    <left>
                                    No records to display.
                                </left>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="BillRecHdrID" UniqueName="BillRecHdrID" Visible="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Name" UniqueName="Name" SortExpression="Name"
                                        DataField="Name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" FilterControlWidth="80%"
                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="250px"
                                        ItemStyle-Width="250px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Carrier" UniqueName="Carrier" SortExpression="Carrier"
                                        DataField="Carrier" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="130px" ItemStyle-Width="130px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn HeaderText="Ecs Bill Date" UniqueName="EcsBilDate" SortExpression="ECSBillDate"
                                        DataField="ECSBillDate" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="75%" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="130px" ItemStyle-Width="130px" CurrentFilterFunction="EqualTo"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy"
                                        DataFormatString="{0:MM-dd-yyyy}" PickerType="None">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn HeaderText="Status" UniqueName="Status" SortExpression="Status"
                                        DataField="Status" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="120px" ItemStyle-Width="120px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Audit?" UniqueName="Audit" SortExpression="AuditFlag"
                                        DataField="AuditFlag" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="75%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="90px" ItemStyle-Width="90px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn HeaderText="Carrier Bill Date" UniqueName="CarBildate"
                                        SortExpression="CarBillDate" DataField="CarBillDate" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" FilterControlWidth="75%" HeaderStyle-HorizontalAlign="Center"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="130px" ItemStyle-Width="130px" CurrentFilterFunction="EqualTo"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Center"
                                        DataFormatString="{0:MM-dd-yyyy}" PickerType="None" FilterDateFormat="MM-dd-yyyy">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn HeaderText="Carrier Bill Num" UniqueName="CarBilNum" SortExpression="CarBillNum"
                                        DataField="CarBillNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="75%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Carrier Billed Amt" UniqueName="CarBilAmt" SortExpression="CarBillAmt"
                                        DataField="CarBillAmt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="75%" DataFormatString="{0:n2}" HeaderStyle-HorizontalAlign="Center"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="EqualTo"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Group Num" UniqueName="GrpNum" SortExpression="GrpNum"
                                        DataField="GrpNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        FilterControlWidth="78%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="CarPtyID" UniqueName="CarPtyID" Visible="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="AddID" UniqueName="AddID" Visible="false">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
</div>
