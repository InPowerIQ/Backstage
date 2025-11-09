<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayPartySearch.ascx.vb"
    Inherits="Tools_Payroll_ucPayParties" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelPty" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfShowGrpIns" runat="server" Value="N" />
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<telerik:RadScriptBlock ID="rsbPtySearch" runat="server">
    <script type="text/javascript">

        function ucPayPartySearch() {
            $find("<%= rtbPayLastName.ClientID %>").set_value("");
            $find("<%= rtbPayFirstName.ClientID %>").set_value("");
            $find("<%= rtbPaySSN.ClientID %>").set_value("");
            $find("<%= rgParty.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
            $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearItems();
            $find("<%= rwPtySearch.ClientID %>").show();
            PayPartyEmptyGrid();
        }

        function Group_OnClientKeyPressing(sender, args) {           
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
                if (args.get_domEvent().keyCode == "13") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                    $find('<%=rbPayPartyFind.ClientID %>').click();
                }
            }
        }

        function rgParty_OnCommand(sender, args) {
            BindPayPartyGrid();
            args.set_cancel(true);
        }

        function rgParty_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

        }

        var startPos = "";
        var endPos = "";
        var scrollPos = "";

        function rgParty_OnRowSelected(sender, args) {
            ucPayPartySearchReturn(args.get_item().get_dataItem()["PtyID"]);
            $find("<%= rwPtySearch.ClientID %>").close();
        }

        function rbPtyFind_OnClientClicked(sender, args) {
            BindPayPartyGrid();
        }

        function BindPayPartyGrid() {
            $find("<%= ralpSelPty.ClientID %>").show("<%= rgParty.ClientID %>");
            var filterCond = "";
            var GrpId = "";
            var masterTableView = $find("<%= rgParty.ClientID %>").get_masterTableView();
            if ($find("<%= rtbPayLastName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND LastName like '" + $find("<%= rtbPayLastName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPayFirstName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND FirstName like '" + $find("<%= rtbPayFirstName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPaySSN.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND SSN like '" + $find("<%= rtbPaySSN.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                filterCond = filterCond + " AND GrpNum like '" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text() + "%'";
            }

            pageIndex = masterTableView.get_currentPageIndex();
            wsPayroll.GetPayPartyList(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, document.getElementById("<%= hfShowGrpIns.ClientID %>").value, GetPtyListSuccess, GetPtyListFailure);
        }

        var pageIndex = "";

        function GetPtyListSuccess(partyList) {
            var rgParty = $find("<%= rgParty.ClientID %>").get_masterTableView();
            if (partyList.length > 0) {
                if (partyList[0].ErrMsg == "SUCCESS") {
                    rgParty.set_virtualItemCount(partyList[0].RowCount);
                    rgParty.set_dataSource(partyList);

                    rgParty.dataBind()
                }
                else {
                    alert(partyList[0].ErrMsg);
                }
            }
            else {
                PayPartyEmptyGrid();
            }
            $find("<%= rwPtySearch.ClientID %>").set_height(document.getElementById("<%= tblPtySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbPaySSN.ClientID %>").focus();
            $find("<%= ralpSelPty.ClientID %>").hide("<%= rgParty.ClientID %>");
            return false;
        }

        function GetPtyListFailure(result) {
            $find("<%= ralpSelPty.ClientID %>").hide("<%= rgParty.ClientID %>");
            alert("Problem in getting party list. Please contact administrator.");
        }

        function PayPartyEmptyGrid() {
            $find("<%= rgParty.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgParty.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgParty.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPtySearch.ClientID %>").set_height(document.getElementById("<%= tblPtySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbPaySSN.ClientID %>").focus();
        }

        function PartyTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {

            }
        }

        function rwPtySearch_OnClientClose(sender, args) {
            $find("<%= rgParty.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgParty.ClientID %>").get_masterTableView().dataBind();
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwPtySearch" runat="server" Title="Persons" VisibleStatusbar="false"
    Width="960px" Height="240px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="rwPtySearch_OnClientClose">
    <ContentTemplate>
        <table id="tblPtySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPaySSN" runat="server" Width="145px" TabIndex="1" onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPayFirstName" runat="server" Width="150px" TabIndex="2"
                        onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPayLastName" runat="server" Width="145px" TabIndex="3"
                        onkeydown="return PartyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num: "></asp:Label>
                </td>
                <td>
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPayPartyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbPtyFind_OnClientClicked" TabIndex="5">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgParty" runat="server" AllowSorting="true" AllowPaging="true"
                        Width="920px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
                        PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                        <ClientSettings ClientEvents-OnCommand="rgParty_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgParty_OnRowSelected"
                            ClientEvents-OnGridCreated="rgParty_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No Party records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="40px"
                                    ItemStyle-Width="40px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="LastName" SortExpression="LastName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Grp Num" DataField="GrpNum" SortExpression="GrpNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="Name" SortExpression="Name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="240px" ItemStyle-Width="240px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="PtyID" Visible="false" DataField="PtyID">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
