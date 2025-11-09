<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderParty.ascx.vb"
    Inherits="Tools_ucProviderParty" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelProviderParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwProviderParty" runat="server" Width="1000px" Height="160px"
    Behaviors="Close,Resize,Move" VisibleStatusbar="false" Title="Provider" OnClientShow="rwProviderParty_OnClientShow">
    <ContentTemplate>
        <table id="tblProviderParty" runat="server" width="100%">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" TabIndex="70" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblPtyId" runat="server" Text="Party ID"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPtyId" runat="server" TabIndex="71" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblPtyName" runat="server" Text="Party Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPtyName" runat="server" TabIndex="72" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblAddress" Text="Address" runat="server"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAddress" runat="server" TabIndex="73" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lbleffectivedate" runat="server" Text="Effective Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server">
                        <DateInput ID="diEffectiveDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="74" runat="server" ClientEvents-OnKeyPress="OnKeyPress">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblTerminationdate" runat="server" Text="Termination Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpTerminationDate" runat="server">
                        <DateInput ID="diTerminationDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="75" runat="server" ClientEvents-OnKeyPress="OnKeyPress">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblAddresstype" runat="server" Text="Address Type "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAddressType" runat="server" TabIndex="76" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <telerik:RadButton ID="rbtnSearch" Text="Search" runat="server" AutoPostBack="false"
                        OnClientClicked="rbtnSearch_OnClientClicked" TabIndex="77">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgProviderParty" runat="server" AllowSorting="true" AllowPaging="false"
                        Font-Size="8pt" Width="100%">
                        <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selProviderParty"
                            Selecting-AllowRowSelect="true" ClientEvents-OnGridCreated="rgProviderParty_OnGridCreated"
                            ClientEvents-OnCommand="rgProviderParty_OnCommand">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No Provider records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Pty ID" DataField="pty_id" SortExpression="pty_id"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Pty Name" DataField="pty_name" SortExpression="pty_name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="250px" ItemStyle-Width="250px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Address" DataField="address" SortExpression="address"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="250px" ItemStyle-Width="250px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Effective Date" DataField="effective_date" SortExpression="effective_date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Termination Date" DataField="termination_date"
                                    SortExpression="termination_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Address Type" DataField="address_type" SortExpression="address_type"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock runat="server" ID="rsbProviderParty">
    <script type="text/javascript">

        var pageIndex = "";
        function ucProviderParty() {
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rtbPtyId.ClientID %>").set_value("");
            $find("<%= rtbPtyName.ClientID %>").set_value("");
            $find("<%= rtbAddress.ClientID %>").set_value("");
            $find("<%= rdpEffectiveDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpTerminationDate.ClientID %>").set_selectedDate("");
            $find("<%= rtbAddressType.ClientID %>").set_value("");
            $find("<%= rwProviderParty.ClientID %>").show();
            EmptyProviderPartyGrid();
        }

        function EmptyProviderPartyGrid() {
            $find("<%= rgProviderParty.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgProviderParty.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgProviderParty.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwProviderParty.ClientID %>").set_height(290);
            $find("<%= rgProviderParty.ClientID %>").GridDataDiv.style.height = "50px"
            $find("<%= rtbSSN.ClientID %>").focus();

        }

        function rgProviderParty_OnCommand(sender, args) {
            BindProviderPartyGrid();
            args.set_cancel(true);
        }


        function BindProviderPartyGrid() {
            $find("<%= ralpSelProviderParty.ClientID %>").show("<%= rgProviderParty.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgProviderParty.ClientID %>").get_masterTableView();
            if ($find("<%= rtbPtyId.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND pty_id like '" + $find("<%= rtbPtyId.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbPtyName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND pty_name like '" + $find("<%= rtbPtyName.ClientID %>").get_value() + "%'";
            }


            if ($find("<%= rtbAddress.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND address like '" + $find("<%= rtbAddress.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbAddressType.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND address_type like '" + $find("<%= rtbAddressType.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND effective_date = '" + $find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }
            if ($find("<%= rdpTerminationDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND termination_date = '" + $find("<%= rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }
            masterTableView.clearSelectedItems();
            pageIndex = masterTableView.get_currentPageIndex();
            wsClaims.GetProviderPartyList(masterTableView.get_sortExpressions().toString(), filterCond, GetProviderPartySuccess, GetProviderPartyFailure);
        }

        function GetProviderPartySuccess(ProviderPartyFindList) {
            var rgProviderParty = $find("<%=  rgProviderParty.ClientID %>").get_masterTableView();
            if (ProviderPartyFindList.length > 0) {
                if (ProviderPartyFindList[0].ErrMsg == "SUCCESS") {
                    rgProviderParty.set_virtualItemCount(ProviderPartyFindList[0].RowCount);
                    rgProviderParty.set_dataSource(ProviderPartyFindList);
                    rgProviderParty.dataBind();
                }
                else {
                    alert(ProviderPartyFindList[0].ErrMsg);
                }
            }
            else {
                EmptyProviderPartyGrid();
            }
            rgProviderParty_OnGridCreated($find("<%= rgProviderParty.ClientID %>"), '');
            $find("<%= rwProviderParty.ClientID %>").set_height(document.getElementById("<%= tblProviderParty.ClientID %>").clientHeight + 40);
            $find("<%= rtbSSN.ClientID %>").focus();
            $find("<%= ralpSelProviderParty.ClientID %>").hide("<%= rgProviderParty.ClientID %>");
            return false;
        }

        function GetProviderPartyFailure(result) {
            $find("<%= ralpSelProviderParty.ClientID %>").hide("<%= rgProviderParty.ClientID %>");
            alert("Problem in getting Provider list. Please contact administrator.");
        }


        function rbtnSearch_OnClientClicked(sender, event) {
            BindProviderPartyGrid();
        }

        function selProviderParty(sender, args) {
            $find("<%= rwProviderParty.ClientID %>").close();
            ucProviderPartyReturn(args.get_item().get_dataItem()["pty_id"], args.get_item().get_dataItem()["fid_ssn"]);
        }

        function rgProviderParty_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (300 > dataHeight) {
                scrollArea.style.height = dataHeight + 25 + "px";
            }
            else {
                scrollArea.style.height = 300 + "px";
            }
        }

        function OnKeyPress(sender, args) {
            if (args.get_domEvent() != null) {
                // when the keybord event is Enter key event             
                if (args._keyCode == 13) {
                    $find("<%= rbtnSearch.ClientID %>").click();
                }
            }
        }

        function rwProviderParty_OnClientShow(sender, args) {
            rgProviderParty_OnGridCreated($find("<%= rgProviderParty.ClientID %>"), '');
        }

    </script>
</telerik:RadScriptBlock>
