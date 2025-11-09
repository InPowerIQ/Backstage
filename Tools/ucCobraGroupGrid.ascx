<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCobraGroupGrid.ascx.vb"
    Inherits="Tools_ucCobraGroupGrid" %>
    <telerik:RadScriptBlock ID="rsbFindCobraGroup" runat="server">
        <script type="text/javascript">
            function ucCobraGroupResult() {            
                //To clear filter expression and filter text box
                var grid = $find("<%= rgCobraGroupGrid.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

                var GrpName = $telerik.findElement(filterRow[0], "Name")
                GrpName.value = "";
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum")
                GrpNum.value = "";              

                ////////////////////////////////////////////////////////////////

                CobraEmptyGrid();
                $find("<%= rwFindCobraGroups.ClientID %>").show();
            }

            function rgCobraGroupGrid_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 10 + "px";
                    }
                    else {
                        scrollArea.style.height = dataHeight + "px";
                    }
                }
            }

            function rgCobraGroupGrid_OnRowSelected(sender, args) {
                ucCobraGroupReturn(args.get_item()._dataItem.GrpID, args.get_item()._dataItem.GrpNum, args.get_item()._dataItem.Name);
                $find("<%= rwFindCobraGroups.ClientID %>").close();
            }

            function CobraEmptyGrid() {
                var rgCobraGroupGrid = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView();
                rgCobraGroupGrid.clearSelectedItems();
                rgCobraGroupGrid.set_virtualItemCount(0);
                rgCobraGroupGrid.set_dataSource(new Array());
                rgCobraGroupGrid.dataBind();
                $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                $find("<%= rgCobraGroupGrid.ClientID %>").get_element().style.height = "100" + "px";
                $find("<%= rgCobraGroupGrid.ClientID %>").repaint();

                $find("<%= rwFindCobraGroups.ClientID %>").set_height(document.getElementById("<%= tblFindCobraGroups.ClientID %>").clientHeight + 50 + "px");
            }

            function rgCobraGroupGrid_OnCommand(sender, args) {
                args.set_cancel(true);

                var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                var txtGrpNum = $telerik.findElement(filterRow[0], "GrpNum")
                var txtGrpName = $telerik.findElement(filterRow[0], "Name")               

                if (txtGrpNum.value == "" && txtGrpName.value == "" )
                    CobraEmptyGrid();
                   // PayrollEmptyGrid();
                else
                    BindCobraGroupGrid();
            }

            function BindCobraGroupGrid() {
                var sortExpression = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_filterExpressions();

                sortExpressionAsSQL = sortExpression.toString();
                filterExpressionAsSQL = filterExpression.toString();

                // Commented by Yogesh on 15-Feb-2016
//                for (var i = 0; i < $find("<%=rgCobraGroupGrid.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
//                    $find("<%=rgCobraGroupGrid.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
//                }

                $find("<%=ralpFindCobraGroup.ClientID %>").show("<%=rgCobraGroupGrid.ClientID %>");
                var masterTableView = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView();
                wsCobra.GetSearchCobraGroups(sortExpressionAsSQL, filterExpressionAsSQL, filterExpression.toList(), GetCobraGrpListSuccess, GetCobraGrpListFailure);
                return false;
            }

            function GetCobraGrpListSuccess(grpList) {
                var rgCobraGroupGrid = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView();
                if (grpList.length > 0) {
                    if (grpList[0].ErrMsg == "SUCCESS") {
                        rgCobraGroupGrid.set_virtualItemCount(grpList[0].RowCount);
                        rgCobraGroupGrid.set_dataSource(grpList)
                        rgCobraGroupGrid.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgCobraGroupGrid.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }

                        if ($find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                            var Height = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_element().clientHeight + 85;

                            $find("<%= rgCobraGroupGrid.ClientID %>").get_element().style.height = Height + "px";
                            $find("<%= rgCobraGroupGrid.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                            $find("<%= rgCobraGroupGrid.ClientID %>").get_element().style.height = "400" + "px";
                            $find("<%= rgCobraGroupGrid.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                            $find("<%= rgCobraGroupGrid.ClientID %>").get_element().style.height = $find("<%= rgCobraGroupGrid.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                            $find("<%= rgCobraGroupGrid.ClientID %>").repaint();
                        }
                    }
                    else {
                        alert(grpList[0].ErrMsg);
                        CobraEmptyGrid();
                    }
                }
                else {
                    CobraEmptyGrid();
                }
                $find("<%= rwFindCobraGroups.ClientID %>").set_height(document.getElementById("<%= tblFindCobraGroups.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwFindCobraGroups.ClientID %>").set_width(document.getElementById("<%= rgCobraGroupGrid.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpFindCobraGroup.ClientID %>").hide("<%=rgCobraGroupGrid.ClientID %>")
            }

            function GetCobraGrpListFailure(result) {
                alert(result.get_message());
            }

        </script>
    </telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindCobraGroups" runat="server" AutoSize="true" Behaviors="Close, Move"
    Modal="true" Title="Groups" VisibleStatusbar="false" DestroyOnClose="true" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblFindCobraGroups" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgCobraGroupGrid" runat="server" Width="700px" AllowFilteringByColumn="true"
                        AllowPaging="false" AutoGenerateColumns="false" AllowSorting="true" AllowMultiRowSelection="false"
                        PageSize="1">
                        <ClientSettings ClientEvents-OnCommand="rgCobraGroupGrid_OnCommand" ClientEvents-OnRowSelected="rgCobraGroupGrid_OnRowSelected"
                            ClientEvents-OnGridCreated="rgCobraGroupGrid_GridCreated">
                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="None"
                            TableLayout="Auto" Width="680px">
                            <NoRecordsTemplate>
                                <center>
                                    No Records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="GrpNum" HeaderText="Group Num" UniqueName="GrpNum"
                                    SortExpression="GrpNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="150px"
                                    ItemStyle-Width="150px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Name" HeaderText="Group Name" UniqueName="Name"
                                    SortExpression="Name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="250px"
                                    ItemStyle-Width="250px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="GrpID" DataField="GrpID" SortExpression="GrpID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="GrpID" Visible="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
              <tr>
                <td>
                    <telerik:RadAjaxLoadingPanel ID="ralpFindCobraGroup" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
