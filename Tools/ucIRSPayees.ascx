<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucIRSPayees.ascx.vb"
    Inherits="Tools_ucIRSPayees" %>
<telerik:RadAjaxLoadingPanel ID="ralpIRSPayees" runat="server">
</telerik:RadAjaxLoadingPanel>
<style type="text/css">
    .rgAltRow
    {
        background-color: #E0E0E0 !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        function ucIRSPayeeSearch() {
            $find("<%= rtbTIN.ClientID %>").set_value("");
            $find("<%= rtbYear.ClientID %>").set_value("");
            $find("<%= rtbFirstPayeeName.ClientID %>").set_value("");
            $find("<%= rtbSeconPayeeName.ClientID %>").set_value("");
            $find("<%= rgIRSPayees.ClientID %>").clearSelectedItems();
            $find("<%= rwIRSPayees.ClientID %>").show();
            EmptyIRSPayeeGrid();
        }

        function rgIRSPayees_OnCommand(sender, args) {
            BindPayeesGrid();
            args.set_cancel(true);
        }              

        function rgIRSPayees_OnRowSelected(sender, args) {
            $find("<%= rwIRSPayees.ClientID %>").close();
            ucIRSPayeeSearchReturn(args.get_item().get_dataItem()["IRSPayeeID"], args.get_item().get_dataItem()["PayeeTIN"], args.get_item().get_dataItem()["IRSYear"], args.get_item().get_dataItem()["FirstPayeeName"], args.get_item().get_dataItem()["SecondPayeeName"], args.get_item().get_dataItem()["Address"], args.get_item().get_dataItem()["ECSAddress"], args.get_item().get_dataItem()["City"], args.get_item().get_dataItem()["State"], args.get_item().get_dataItem()["Zip"], args.get_item().get_dataItem()["Phone"], args.get_item().get_dataItem()["AccNum"]);
        }

        function rbPayeeFind_OnClientClicked(sender, args) {
            BindPayeesGrid();
        }

        function BindPayeesGrid() {
            $find("<%= ralpIRSPayees.ClientID %>").show("<%= rgIRSPayees.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgIRSPayees.ClientID %>").get_masterTableView();

            if ($find("<%= rtbTIN.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND PayeeTIN = '" + $find("<%= rtbTIN.ClientID %>").get_value() + "'";
            }
            if ($find("<%= rtbYear.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND IRSYear = '" + $find("<%= rtbYear.ClientID %>").get_value() + "'";
            }
            if ($find("<%= rtbFirstPayeeName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND FirstPayeeName like '" + $find("<%= rtbFirstPayeeName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbSeconPayeeName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND SecondPayeeName like '" + $find("<%= rtbSeconPayeeName.ClientID %>").get_value() + "%'";
            }

            if (filterCond != "") {
                if (masterTableView.get_sortExpressions().toString() == "")
                    ws1099.GetIRSPayeesList(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), "", filterCond, GetIRSPayeesListSuccess, GetIRSPayeesListFailure);
                else
                    ws1099.GetIRSPayeesList(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterCond, GetIRSPayeesListSuccess, GetIRSPayeesListFailure);
            } else
                EmptyIRSPayeeGrid();
        }

        function GetIRSPayeesListSuccess(IRSPayeesList) {           
            var rgIRSPayees = $find("<%= rgIRSPayees.ClientID %>").get_masterTableView();
            if (IRSPayeesList.length > 0) {
                if (IRSPayeesList[0].ErrMsg == "SUCCESS") {
                    rgIRSPayees.set_virtualItemCount(IRSPayeesList[0].RowCount);
                    rgIRSPayees.set_dataSource(IRSPayeesList);
                    rgIRSPayees.dataBind();
                }
                else {
                    alert(IRSPayeesList[0].ErrMsg);
                }
            }
            else {
                EmptyIRSPayeeGrid();
            }
            $find("<%= rtbTIN.ClientID %>").focus();         
            $find("<%= ralpIRSPayees.ClientID %>").hide("<%= rgIRSPayees.ClientID %>");
        }

        function GetIRSPayeesListFailure(result) {
            $find("<%= ralpIRSPayees.ClientID %>").hide("<%= rgIRSPayees.ClientID %>");
            alert(result.get_message());
        }

        function EmptyIRSPayeeGrid() {          
            $find("<%= rgIRSPayees.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgIRSPayees.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgIRSPayees.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rtbTIN.ClientID %>").focus();
            $find("<%= ralpIRSPayees.ClientID %>").hide("<%= rgIRSPayees.ClientID %>");
        }

        function IRSTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                BindPayeesGrid();
            }
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwIRSPayees" runat="server" AutoSize="true" Behaviors="Close,Move"
    Width="720px" Modal="true" Title="IRS Payees" KeepInScreenBounds="true" VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tblIRSPayees" runat="server">
            <tr>
                <td style="width: 100px;">
                    <asp:Label ID="lblTIN" runat="server" Text="TIN:"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbTIN" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 100px;">
                    <asp:Label ID="lblYear" runat="server" Text="Year:">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbYear" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="white-space: nowrap;">
                    <asp:Label ID="lblFirstPayeeName" runat="server" Text="First Payee Name:"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstPayeeName" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td style="white-space: nowrap;">
                    <asp:Label ID="lblSecondPayeeName" runat="server" Text="Second Payee Name:"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSeconPayeeName" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPayeeFind" runat="server" Text="Find" OnClientClicked="rbPayeeFind_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgIRSPayees" runat="server" AllowSorting="true" AllowPaging="true"
                        PagerStyle-AlwaysVisible="true" PageSize="10" PagerStyle-PageButtonCount="15"
                        PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-Visible="true" Width="700px">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgIRSPayees_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgIRSPayees_OnRowSelected">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Middle" AllowMultiColumnSorting="true"
                            CommandItemDisplay="None" AutoGenerateColumns="false">
                            <NoRecordsTemplate>
                                <center>
                                    No IRS Payees found</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="TIN" DataField="PayeeTIN" SortExpression="PayeeTIN"
                                    HeaderStyle-Wrap="false" ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Year" DataField="IRSYear" SortExpression="IRSYear"
                                    HeaderStyle-Wrap="false" ItemStyle-Wrap="false" HeaderStyle-Width="50px" ItemStyle-Width="50px"
                                    ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Payee Name" DataField="FirstPayeeName"
                                    SortExpression="FirstPayeeName" HeaderStyle-Wrap="false" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Second Payee Name" DataField="SecondPayeeName"
                                    SortExpression="SecondPayeeName" HeaderStyle-Wrap="false" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="Address" SortExpression="Address"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="ECSAddress" SortExpression="ECSAddress"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="City" SortExpression="City" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="State" SortExpression="State" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="Zip" SortExpression="Zip" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="Phone" SortExpression="Phone" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="AccNum" SortExpression="AccNum"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="" DataField="IRSPayeeID" SortExpression="IRSPayeeID"
                                    Display="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
