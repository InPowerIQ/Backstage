<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFindBnkAccnts.ascx.vb"
    Inherits="Admin_ucFindBnkAccnts" %>
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        var whereCond = "";        

        function ucSearchBank(whereStr) {            
            WhereCond = whereStr;
            var grid = $find("<%= rgFind.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
            var txtCode = $telerik.findElement(filterRow[0], "BnkCode")
            txtCode.value = "";
            var txtDescription = $telerik.findElement(filterRow[0], "Description")
            txtDescription.value = "";
            var txtNum = $telerik.findElement(filterRow[0], "BnkAccNum")
            txtNum.value = "";

            $find("<%= rwFindBnkAccnts.ClientID %>").show();
            FindBnkAccntsEmptyGrid();
        }

        function rgFind_OnRowSelected(sender, args) {
            $find("<%= rwFindBnkAccnts.ClientID %>").close();            
            ucFindBnkAcctsReturn(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("BnkAccID"), args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("BnkCode"), args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("Description"));            
        }


        function rgFind_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = 300 + "px";
                }
            }
        }

        function FindBnkAccntsEmptyGrid() {
            var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();
            rgFind.clearSelectedItems();
            rgFind.set_virtualItemCount(0);
            rgFind.set_dataSource(new Array());
            rgFind.dataBind();
            rgFind_OnGridCreated($find("<%= rgFind.ClientID %>"), '');
            $find("<%= rgFind.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            $find("<%= rwFindBnkAccnts.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
        }


        function BindBnkGrid() {
            var sortExpressions = $find("<%= rgFind.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFind.ClientID %>").get_masterTableView().get_filterExpressions();

            for (var i = 0; i < $find("<%= rgFind.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%= rgFind.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            $find("<%= ralpFindBank.ClientID %>").show("<%= rgFind.ClientID %>");
            var masterTableView = $find("<%= rgFind.ClientID %>").get_masterTableView();

            wsBackStage.GetBankAccounts(WhereCond, sortExpressions.toString(), filterExpressions.toString(), filterExpressions.toList(), GetBankListSuccess, GetBankListFailure);
            return false;
        }

        function GetBankListSuccess(Banklist) {
            var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();

            if (Banklist.length > 0) {
                if (Banklist[0].ErrMsg == "SUCCESS") {
                    rgFind.clearSelectedItems();
                    rgFind.set_virtualItemCount(Banklist[0].RowCount);
                    rgFind.set_dataSource(Banklist)
                    rgFind.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgFind.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }
                    rgFind_OnGridCreated(grid, '');
                }
                else {
                    alert(Banklist[0].ErrMsg);
                }
            }
            else {
                FindBnkAccntsEmptyGrid();
            }

            $find("<%= rwFindBnkAccnts.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwFindBnkAccnts.ClientID %>").set_width(document.getElementById("<%= rgFind.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindBank.ClientID %>").hide("<%= rgFind.ClientID %>")

        }

        function GetBankListFailure(result) {
            alert(result.get_message());
        }

        function rgFind_OnCommand(sender, args) {
            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtCode = $telerik.findElement(filterRow[0], "BnkCode");
            var txtDescription = $telerik.findElement(filterRow[0], "Description");
            var txtNum = $telerik.findElement(filterRow[0], "BnkAccNum");

            if (txtCode.value == "" && txtDescription.value == "" && txtNum.value == "") {
                FindBnkAccntsEmptyGrid();
            }
            else {
                BindBnkGrid();
            }
        }
        
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindBnkAccnts" runat="server" AutoSize="true" Modal="true"
    Title="Bank Account" Behaviors="Move, Close" KeepInScreenBounds="true" VisibleStatusbar="false"
    DestroyOnClose="true">
    <ContentTemplate>
        <table id="tblFind" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFind" runat="server" AllowSorting="True" CellSpacing="0" GridLines="None"
                        ShowGroupPanel="false" Width="750px">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings AllowDragToGroup="false">
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                            <ClientEvents OnGridCreated="rgFind_OnGridCreated" OnRowSelected="rgFind_OnRowSelected"
                                OnCommand="rgFind_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BnkAccID, BnkCode, bnk_acc_num, Description"
                            ClientDataKeyNames="BnkAccID, BnkCode, bnk_acc_num, Description" AllowFilteringByColumn="true">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="BnkCode" HeaderText="Bank Account" ReadOnly="True"
                                    AndCurrentFilterFunction="StartsWith" SortExpression="BnkCode" UniqueName="BnkCode"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BnkAccNum" HeaderText="Account Number" ReadOnly="True"
                                    SortExpression="BnkAccNum" UniqueName="BnkAccNum" AutoPostBackOnFilter="true"
                                    AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" HeaderText="Description" ReadOnly="True"
                                    AndCurrentFilterFunction="StartsWith" SortExpression="Description" UniqueName="Description"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="BnkAccID" Visible="false" DataField="BnkAccID">
                                </telerik:GridBoundColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:HiddenField ID="hfBnkAccid" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadAjaxLoadingPanel ID="ralpFindBank" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
