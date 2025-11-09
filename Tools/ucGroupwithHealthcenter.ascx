<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupwithHealthcenter.ascx.vb"
    Inherits="Tools_ucGroupwithHealthcenter" %>
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">
        var sortExpressionsAsSQL, filterExpressionsAsSQL;

        function ucSearchGroupWithHC() {
            //To clear filter expression and filter text box
            var grid = $find("<%= rgFindGroup.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var txtName = $telerik.findElement(filterRow[0], "Name")
            txtName.value = "";
            var txtGrpNum = $telerik.findElement(filterRow[0], "GrpNum")
            txtGrpNum.value = "";
        
            var txtHealthCenter = $telerik.findElement(filterRow[0], "HealthCenter")
            txtHealthCenter.value = "";
               
            EmptyGrid();

            $find("<%= rwFindGroup.ClientID %>").show();
        }


        function rgFindGroup_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    alert(dataHeight);
                    scrollArea.style.height = dataHeight + "px";
                }
            }
        }

        function rgFindGroup_OnRowSelected(sender, args) {

            $find("<%= rwFindGroup.ClientID %>").close();
            var GrpID = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("GrpID");
            var HealthcenterId = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("HCID");
            var AcaReportBasis = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("AcaReportBasis");

            ucSearchGroupWithHCResult(args.get_item()._dataItem.GrpNum, GrpID, HealthcenterId, AcaReportBasis, args.get_item()._dataItem.Name, "GRIDSEL");
        }

        function EmptyGrid() {
            var rgFindGroup = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
            rgFindGroup.clearSelectedItems();
            rgFindGroup.set_virtualItemCount(0);
            rgFindGroup.set_dataSource(new Array());
            rgFindGroup.dataBind();

            $find("<%= rgFindGroup.ClientID %>").get_element().style.height = "100" + "px";
            $find("<%= rgFindGroup.ClientID %>").repaint();

            $find("<%= rwFindGroup.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
        }

        function rgFindGroup_OnCommand(sender, args) {
            args.set_cancel(true);

            var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
            var txtName = $telerik.findElement(filterRow[0], "Name");
            var txtGrpNum = $telerik.findElement(filterRow[0], "GrpNum");
            var txtHealthCenter = $telerik.findElement(filterRow[0], "HealthCenter");
          
            if (txtName.value == "" && txtGrpNum.value == "" && txtHealthCenter.value == "") {
                EmptyGrid();
               
            }
            else {
               
                BindGrpGrid();
            }
        }

     
        function BindGrpGrid() {
            var sortExpressions = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString().replace("[HealthCenter]","UPPER(HealthCenter)");

            for (var i = 0; i < $find("<%=rgFindGroup.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgFindGroup.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            $find("<%= ralpFindGrp.ClientID %>").show("<%= rgFindGroup.ClientID %>");
            var masterTableView = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
            wsPMSystem.GetGrpwithHealthCenter(sortExpressionsAsSQL, filterExpressionsAsSQL, GetGrpListSuccess, GetGrpListFailure);
            return false;
        }

        function GetGrpListSuccess(grpList) {
            var rgFindGroup = $find("<%= rgFindGroup.ClientID %>").get_masterTableView();
            if (grpList.length > 0) {
                if (grpList[0].ErrMsg == "SUCCESS") {
                    rgFindGroup.clearSelectedItems();
                    rgFindGroup.set_virtualItemCount(grpList[0].RowCount);
                    rgFindGroup.set_dataSource(grpList)
                    rgFindGroup.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgFindGroup.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }

                    if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                        var Height = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 65;
                        $find("<%= rgFindGroup.ClientID %>").get_element().style.height = Height + "px";
                        $find("<%= rgFindGroup.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                        $find("<%= rgFindGroup.ClientID %>").get_element().style.height = "400" + "px";
                        $find("<%= rgFindGroup.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                        $find("<%= rgFindGroup.ClientID %>").get_element().style.height = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                        $find("<%= rgFindGroup.ClientID %>").repaint();
                    }
                }
                else {
                    alert(grpList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }

            $find("<%= rwFindGroup.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwFindGroup.ClientID %>").set_width(document.getElementById("<%= rgFindGroup.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindGrp.ClientID %>").hide("<%= rgFindGroup.ClientID %>")
        }

        function GetGrpListFailure(result) {
            alert(result.get_message());
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindGroup" runat="server" AutoSize="True" Behaviors="Move,Close"
    DestroyOnClose="true" Modal="True" Title="Group" KeepInScreenBounds="true" VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tblFindGroup" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgFindGroup" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                        Width="670px" AllowMultiRowSelection="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgFindGroup_OnCommand" ClientEvents-OnRowSelected="rgFindGroup_OnRowSelected"
                            ClientEvents-OnGridCreated="rgFindGroup_GridCreated">
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                            TableLayout="Auto" ClientDataKeyNames="GrpID ,HCID, AcaReportBasis,Name" DataKeyNames="GrpID"
                            Width="670px">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="GrpNum" HeaderText="Group Num" UniqueName="GrpNum"
                                    SortExpression="GrpNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    FilterControlWidth="65px" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="Name" UniqueName="Name" SortExpression="Name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="200px" ItemStyle-Width="200px" HeaderStyle-HorizontalAlign="Center"
                                    FilterControlWidth="150px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Health Center" DataField="HealthCenter" UniqueName="HealthCenter"
                                    SortExpression="HealthCenter" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-Width="250px" ItemStyle-Width="250px" ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center"
                                    FilterControlWidth="150px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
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
                    <telerik:RadAjaxLoadingPanel ID="ralpFindGrp" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
          
        </table>
    </ContentTemplate>
</telerik:RadWindow>
