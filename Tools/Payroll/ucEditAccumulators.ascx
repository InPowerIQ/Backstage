<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucEditAccumulators.ascx.vb"
    Inherits="Tools_Payroll_ucEditAccumulators" %>
<telerik:RadAjaxLoadingPanel ID="ralpFindGroups" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbEditAccumulators" runat="server">
    <script type="text/javascript">
        var sortExpressionsAsSQL, filterExpressionsAsSQL;

        function ucEditAccumulators() {
            //To clear filter expression and filter text box
            var grid = $find("<%= rgFindGroups.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtGRP_NUM = $telerik.findElement(filterRow[0], "GRP_NUM")
            txtGRP_NUM.value = "";

            var txtPAYROLL_TYPE = $telerik.findElement(filterRow[0], "PAYROLL_TYPE")
            txtPAYROLL_TYPE.value = "";

            var txtPAYROLL_DATE = $telerik.findElement(filterRow[0], "PAYROLL_DATE")
            txtPAYROLL_DATE.value = "";

            var txtCHECK_DATE = $telerik.findElement(filterRow[0], "CHECK_DATE")
            txtCHECK_DATE.value = "";

            var txtSTATUS = $telerik.findElement(filterRow[0], "STATUS")
            txtSTATUS.value = "";

            var txtGROUP_NAME = $telerik.findElement(filterRow[0], "GROUP_NAME")
            txtGROUP_NAME.value = "";



            EmptyGrid();
            $find("<%= rwFindGroups.ClientID %>").show();

        }

        function rgFindGroups_OnRowSelected(sender, args) {
            $find("<%= rwFindGroups.ClientID%>").close();
            ucEditAccumulatorsReturn(args.get_item()._dataItem.GRP_ID, args.get_item()._dataItem.PAY_HDR_ID, args.get_item()._dataItem.PAY_TXN_ID);

        }

        function EmptyGrid() {
            var rgFindGroups = $find("<%= rgFindGroups.ClientID %>").get_masterTableView();
            rgFindGroups.clearSelectedItems();
            rgFindGroups.set_virtualItemCount(0);
            rgFindGroups.set_dataSource(new Array());
            rgFindGroups.dataBind();

            rgFindGroups_OnGridCreated($find("<%= rgFindGroups.ClientID %>"), '');
            $find("<%= rwFindGroups.ClientID %>").set_height(document.getElementById("<%= tblEditPayrollAccumulators.ClientID %>").clientHeight + 50);

        }


        function rgFindGroups_OnCommand(sender, args) {
            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtGRP_NUM = $telerik.findElement(filterRow[0], "GRP_NUM");
            var txtPAYROLL_TYPE = $telerik.findElement(filterRow[0], "PAYROLL_TYPE");
            var txtPAYROLL_DATE = $telerik.findElement(filterRow[0], "PAYROLL_DATE");
            var txtCHECK_DATE = $telerik.findElement(filterRow[0], "CHECK_DATE");
            var txtSTATUS = $telerik.findElement(filterRow[0], "STATUS");
            var txtGROUP_NAME = $telerik.findElement(filterRow[0], "GROUP_NAME");

            if (txtGRP_NUM.value == "" && txtPAYROLL_TYPE.value == "" && txtPAYROLL_DATE.value == "" && txtCHECK_DATE.value == "" && txtSTATUS.value == "" && txtGROUP_NAME.value == "")
                EmptyGrid();
            else
                BindBatchGrid();
        }


        function BindBatchGrid() {
            var sortExpressions = $find("<%= rgFindGroups.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFindGroups.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();




            $find("<%= ralpFindGroups.ClientID %>").show("<%= rgFindGroups.ClientID %>");

            wsPayroll.GetFindGrp(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetGroupsSuccess, GetGroupsFailure);
            return false;
        }


        function GetGroupsSuccess(FindGrpList) {
            var rgFindGroups = $find("<%= rgFindGroups.ClientID%>").get_masterTableView();
            if (FindGrpList.length > 0) {
                if (FindGrpList[0].errmsg == "SUCCESS") {

                    rgFindGroups.set_virtualItemCount(FindGrpList[0].RowCount);
                    rgFindGroups.set_dataSource(FindGrpList);
                    rgFindGroups.dataBind();


                }
                else {
                    alert(FindGrpList[0].errmsg);
                }
            }
            else {
                EmptyGrid();

            }

            rgFindGroups_OnGridCreated($find("<%= rgFindGroups.ClientID %>"), '');
            $find("<%= rwFindGroups.ClientID %>").set_height(document.getElementById("<%= tblEditPayrollAccumulators.ClientID %>").clientHeight + 50);

            $find("<%= ralpFindGroups.ClientID %>").hide("<%= rgFindGroups.ClientID %>")
        }




        function GetGroupsFailure() {
            alert("Problem in Groups. Please contact Administrator.");
        }

        function rwFindGroups_OnClientShow(sender, args) {
            rgFindGroups_OnGridCreated($find("<%= rgFindGroups.ClientID %>"), '');
        }

        function rgFindGroups_OnGridCreated(sender, args) {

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
<telerik:RadWindow ID="rwFindGroups" runat="server" AutoSize="True" Behaviors="Move,Close"
    DestroyOnClose="true" Modal="True" Title="Find Groups" KeepInScreenBounds="true"
    VisibleStatusbar="false" OnClientShow="rwFindGroups_OnClientShow">
    <ContentTemplate>
        <table id="tblEditPayrollAccumulators" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgFindGroups" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" AllowFilteringByColumn="True"
                        Width="750px">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgFindGroups_OnGridCreated" OnRowSelected="rgFindGroups_OnRowSelected"
                                OnCommand="rgFindGroups_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                            TableLayout="Auto">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="GRP_NUM" HeaderText="Group" SortExpression="GRP_NUM"
                                    FilterControlAltText="Filter GRP_NUM column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="GRP_NUM" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAYROLL_TYPE" HeaderText="Payroll Type" SortExpression="PAYROLL_TYPE"
                                    FilterControlAltText="Filter PAYROLL_TYPE column" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" UniqueName="PAYROLL_TYPE" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PAYROLL_DATE" HeaderText="Payroll Date" SortExpression="PAYROLL_DATE"
                                    FilterControlAltText="Filter PAYROLL_DATE column" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" UniqueName="PAYROLL_DATE" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_DATE" HeaderText="Check Date" SortExpression="CHECK_DATE"
                                    FilterControlAltText="Filter CHECK_DATE column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="CHECK_DATE" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                    HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GROUP_NAME" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter GROUP_NAME column" HeaderText="Group Name" SortExpression="GROUP_NAME"
                                    UniqueName="GROUP_NAME" FilterControlWidth="70%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="GRP_ID" DataField="GRP_ID" SortExpression="GRP_ID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="GRP_ID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="PAY_HDR_ID" DataField="PAY_HDR_ID" SortExpression="PAY_HDR_ID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="PAY_HDR_ID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="PAY_TXN_ID" DataField="PAY_TXN_ID" SortExpression="PAY_TXN_ID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="PAY_TXN_ID" Visible="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
