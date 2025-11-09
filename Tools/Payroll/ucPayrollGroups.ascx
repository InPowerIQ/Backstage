<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollGroups.ascx.vb"
    Inherits="Tools_PayrollGroups" %>
<telerik:RadScriptBlock ID="rsbFindPayGroups" runat="server">
    <script type="text/javascript">
        var PayCliIn = "";
        var clearFilter = "NO";

        function ucPaySearchGroup(PayCli) {
            //To clear filter expression and filter text box
            var grid = $find("<%= rgPayrollGroups.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

            var GrpName = $telerik.findElement(filterRow[0], "Name")
            GrpName.value = "";
            var GrpNum = $telerik.findElement(filterRow[0], "GrpNum")
            GrpNum.value = "";
            var legalName = $telerik.findElement(filterRow[0], "legalName")
            legalName.value = "";

            // Updated by Poorna K on 03-01-2017 ------ Begin ------
            var Hold = $telerik.findControl(filterRow[0], "rcbHoldFlag")
            if (Hold.get_value() != "All") {
                clearFilter = "YES";
                Hold.findItemByText("All").select();
                clearFilter = "NO";
            }
            // ------------------End-----------------------------

            ////////////////////////////////////////////////////////////////
            PayCliIn = PayCli;
            PayrollEmptyGrid();
            $find("<%= rwFindPayGroups.ClientID %>").show();
        }

        function rgPayrollGroups_GridCreated(sender, args) {           
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (180 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = dataHeight + "px";
                }
            }
        }


        function rgPayrollGroups_OnRowSelected(sender, args) {
            ucPayGroupResult(args.get_item()._dataItem.GrpID, args.get_item()._dataItem.ClientPayInfoID, args.get_item()._dataItem.GrpNum, args.get_item()._dataItem.legalName, args.get_item()._dataItem.Name);
            $find("<%= rwFindPayGroups.ClientID %>").close();
        }

        function PayrollEmptyGrid() {
            var rgPayrollGroups = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView();
            rgPayrollGroups.clearSelectedItems();
            rgPayrollGroups.set_virtualItemCount(0);
            rgPayrollGroups.set_dataSource(new Array());
            rgPayrollGroups.dataBind();
            $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            $find("<%= rgPayrollGroups.ClientID %>").get_element().style.height = "120" + "px";
            $find("<%= rgPayrollGroups.ClientID %>").repaint();

            $find("<%= rwFindPayGroups.ClientID %>").set_height(document.getElementById("<%= tblFindPayGroups.ClientID %>").clientHeight + 50 + "px");
        }

        function rgPayrollGroups_OnCommand(sender, args) {
            args.set_cancel(true);
            if (clearFilter == "NO") {
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    BindPayGroupGrid();
                }
                else {
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtGrpNum = $telerik.findElement(filterRow[0], "GrpNum")
                    var txtGrpName = $telerik.findElement(filterRow[0], "Name")
                    var txtlglName = $telerik.findElement(filterRow[0], "legalName")
                    var rcbHoldFlag = $telerik.findElement(filterRow[0], "rcbHoldFlag")
                    if (txtGrpNum.value == "" && txtGrpName.value == "" && txtlglName.value == "" && rcbHoldFlag.value == "")
                        PayrollEmptyGrid();
                }
            }
        }

        function BindPayGroupGrid() {
            var sortExpression = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpression = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_filterExpressions();
            var rgPayrollGroups = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView();

            sortExpressionAsSQL = sortExpression.toString();
            filterExpressionAsSQL = filterExpression.toString();

            for (var i = 0; i < $find("<%=rgPayrollGroups.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                $find("<%=rgPayrollGroups.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
            }

            $find("<%=ralpFindPayGrp.ClientID %>").show("<%=rgPayrollGroups.ClientID %>");
            var masterTableView = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView();
            wsPayroll.GetPayGrpList(sortExpressionAsSQL, PayCliIn, filterExpressionAsSQL, filterExpression.toList(), rgPayrollGroups.get_currentPageIndex(), rgPayrollGroups.get_pageSize(), GetPayGrpListSuccess, GetPayGrpListFailure);
            return false;
        }

        function GetPayGrpListSuccess(grpList) {
            var rgPayrollGroups = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView();
            if (grpList.length > 0) {
                if (grpList[0].ErrMsg == "SUCCESS") {
                    rgPayrollGroups.set_virtualItemCount(grpList[0].RowCount);
                    rgPayrollGroups.set_dataSource(grpList)
                    rgPayrollGroups.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgPayrollGroups.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }

                    if ($find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                        var Height = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_element().clientHeight + 100;

                        $find("<%= rgPayrollGroups.ClientID %>").get_element().style.height = Height + "px";
                        $find("<%= rgPayrollGroups.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                        $find("<%= rgPayrollGroups.ClientID %>").get_element().style.height = "400" + "px";
                        $find("<%= rgPayrollGroups.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                        $find("<%= rgPayrollGroups.ClientID %>").get_element().style.height = $find("<%= rgPayrollGroups.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                        $find("<%= rgPayrollGroups.ClientID %>").repaint();
                    }
                }
                else {
                    alert(grpList[0].ErrMsg);
                }
            }
            else {
                PayrollEmptyGrid();
            }
            $find("<%= rwFindPayGroups.ClientID %>").set_height(document.getElementById("<%= tblFindPayGroups.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwFindPayGroups.ClientID %>").set_width(document.getElementById("<%= rgPayrollGroups.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindPayGrp.ClientID %>").hide("<%=rgPayrollGroups.ClientID %>")
        }


        function GetPayGrpListFailure(result) {
            alert(result.get_message());
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());

                }
            }
        }

        function rgPayrollGroups_OnRowDataBound(sender, args) {
            //For Creating Checkbox add into template columns
            var HoldFlag = args.get_dataItem()["Hold"];
            var chkHoldFlag = args.get_item().findElement("chkHoldFlag");
            chkHoldFlag.type = "checkbox";
            chkHoldFlag.disabled = true;

            if (HoldFlag == "Y") {
                chkHoldFlag.checked = true;
            }
            else {
                chkHoldFlag.checked = false;
            }

        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindPayGroups" runat="server" AutoSize="true" Behaviors="Close, Move"
    Modal="true" Title="Payroll Client" VisibleStatusbar="false" DestroyOnClose="true"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblFindPayGroups" runat="server">
            <tr>
                <td align="center">
                    <telerik:RadGrid ID="rgPayrollGroups" runat="server" Width="1000px" AllowFilteringByColumn="true"
                        AllowPaging="true" AutoGenerateColumns="false" AllowSorting="true" AllowMultiRowSelection="false"
                        PageSize="10" PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="10"
                        PagerStyle-Mode="NumericPages">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgPayrollGroups_OnCommand" ClientEvents-OnRowSelected="rgPayrollGroups_OnRowSelected"
                            ClientEvents-OnGridCreated="rgPayrollGroups_GridCreated" ClientEvents-OnRowDataBound="rgPayrollGroups_OnRowDataBound">
                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="None"
                            TableLayout="Auto" Width="980px">
                            <NoRecordsTemplate>
                                <center>
                                    No Records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false"
                                    ItemStyle-VerticalAlign="Top">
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
                                <telerik:GridBoundColumn DataField="legalName" UniqueName="legalName" SortExpression="legalName"
                                    HeaderStyle-Font-Bold="true" HeaderText="Legal Name" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="250px"
                                    ItemStyle-Width="250px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Hold" FilterControlAltText="Filter Hold column"
                                    HeaderText="Hold?" SortExpression="Hold" UniqueName="Hold" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbHoldFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Hold").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbHoldFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbHoldFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbHoldFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Hold", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Hold", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkHoldFlag" runat="server" SkinID="NoBold" Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn HeaderText="GrpID" DataField="GrpID" SortExpression="GrpID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="GrpID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Client_pay_info_id" DataField="ClientPayInfoID"
                                    SortExpression="Clientpayinfoid" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" UniqueName="Clientpayinfoid" Visible="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadAjaxLoadingPanel ID="ralpFindPayGrp" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
