<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchCommGroups.ascx.vb"
    Inherits="Tools_ucSearchCommGroups" %>
<telerik:RadScriptBlock ID="rsbSelectCommGrp" runat="server">
    <script type="text/javascript">

        var sortExpressionsAsSQL, filterExpressionsAsSQL;

        function ucSearchCommGroup() {
            //To clear filter expression and filter text box
            var grid = $find("<%= rgFindCommGroup.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtName = $telerik.findElement(filterRow[0], "Name")
            txtName.value = "";


            EmptyGrid();

            $find("<%= rwFindCommGroup.ClientID %>").show();
            txtName.focus();
        }

        function rgFindCommGroup_OnCommand(sender, args) {

            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtName = $telerik.findElement(filterRow[0], "Name");


            if (txtName.value == "")
                EmptyGrid();
            else
                BindCommGrpGrid();

        }

        function EmptyGrid() {
            var rgFindCommGroup = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView();
            rgFindCommGroup.clearSelectedItems();
            rgFindCommGroup.set_virtualItemCount(0);
            rgFindCommGroup.set_dataSource(new Array());
            rgFindCommGroup.dataBind();
            $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            $find("<%= rgFindCommGroup.ClientID %>").get_element().style.height = "100" + "px";

            $find("<%= rgFindCommGroup.ClientID %>").repaint();

            $find("<%= rwFindCommGroup.ClientID %>").set_height(document.getElementById("<%= tblFindCommGroup.ClientID %>").clientHeight + 50 + "px");

        }

        function rgFindCommGroup_OnRowSelected(sender, args) {

            var CommGrpID = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("CommGrpID");
            var Name = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("Name");
            var ReceivableType = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ReceType");
            var GrpID = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("GrpID");

            ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID);
            $find("<%= rwFindCommGroup.ClientID %>").close();

        }

        function rgFindCommGroup_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                   
                    scrollArea.style.height = dataHeight + "px";
                }
            }

        }

        function BindCommGrpGrid() {
            var sortExpressions = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            for (var i = 0; i < $find("<%=rgFindCommGroup.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgFindCommGroup.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            $find("<%= ralpFindCommGrp.ClientID %>").show("<%= rgFindCommGroup.ClientID %>");
            var masterTableView = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView();
            wsCommission.GetCommGrpList(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetCommGrpListSuccess, GetCommGrpListFailure);
            return false;
        }

        function GetCommGrpListSuccess(grpList) {
            var rgFindCommGroup = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView();
            if (grpList.length > 0) {
                if (grpList[0].ErrMsg == "SUCCESS") {
                    rgFindCommGroup.clearSelectedItems();
                    rgFindCommGroup.set_virtualItemCount(grpList[0].RowCount);
                    rgFindCommGroup.set_dataSource(grpList)
                    rgFindCommGroup.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgFindCommGroup.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }

                    if ($find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                        var Height = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 55;
                        $find("<%= rgFindCommGroup.ClientID %>").get_element().style.height = Height + "px";
                        $find("<%= rgFindCommGroup.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                        $find("<%= rgFindCommGroup.ClientID %>").get_element().style.height = "400" + "px";
                        $find("<%= rgFindCommGroup.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                        $find("<%= rgFindCommGroup.ClientID %>").get_element().style.height = $find("<%= rgFindCommGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                        $find("<%= rgFindCommGroup.ClientID %>").repaint();
                    }
                }
                else {
                    alert(grpList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }

            $find("<%= rwFindCommGroup.ClientID %>").set_height(document.getElementById("<%= tblFindCommGroup.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwFindCommGroup.ClientID %>").set_width(document.getElementById("<%= rgFindCommGroup.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindCommGrp.ClientID %>").hide("<%= rgFindCommGroup.ClientID %>")
        }

        function GetCommGrpListFailure(result) {
            alert(result.get_message());
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindCommGroup" runat="server" AutoSize="True" Behaviors="Move,Close"
    DestroyOnClose="true" Modal="True" Title="Commission Group" KeepInScreenBounds="true"
    VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tblFindCommGroup" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgFindCommGroup" runat="server" AllowFilteringByColumn="true"
                        AllowPaging="false" AllowSorting="true" AutoGenerateColumns="false" GridLines="None"
                        PageSize="1" Width="600px" AllowMultiRowSelection="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgFindCommGroup_OnCommand" ClientEvents-OnRowSelected="rgFindCommGroup_OnRowSelected"
                            ClientEvents-OnGridCreated="rgFindCommGroup_GridCreated">
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                            TableLayout="Auto" ClientDataKeyNames="CommGrpID,Name,ReceType,GrpID"
                            Width="580px">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="Name" UniqueName="Name" SortExpression="Name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="300px" ItemStyle-Width="300px" HeaderStyle-HorizontalAlign="Center"
                                    FilterControlWidth="480px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                        <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                        </HeaderContextMenu>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadAjaxLoadingPanel ID="ralpFindCommGrp" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
