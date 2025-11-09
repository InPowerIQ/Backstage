<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimsAccumsearch.ascx.vb"
    Inherits="Tools_ucClaimsAccumsearch" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwAccumPartySearch" runat="server" Title="Persons" VisibleStatusbar="false"
    Width="680px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblAccumPartySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN/Member ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAccumSSN" runat="server" Width="145px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAccumFirstName" runat="server" Width="150px" TabIndex="2">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbAccumLastName" runat="server" Width="145px" TabIndex="3">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblDOB" runat="server" Text="DOB : "></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpAccumdob" runat="server" Width="110px" MaxDate="01-01-3000"
                        MinDate="01-01-1800">
                        <DateInput ID="diDOB" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" runat="server"
                            TabIndex="4">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbAccumPartyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbAccumPartyFind_OnClientClicked" TabIndex="5">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgAccumParties" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="635px" Font-Size="8pt" EnableViewState="false" TabIndex="6">
                        <ClientSettings ClientEvents-OnCommand="rgAccumParties_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="AccumselParty">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No Party records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="first_name" SortExpression="first_name"
                                    UniqueName="first_name" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="birth_date" SortExpression="birth_date"
                                    UniqueName="birth_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" DataFormatString="{0:d}"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Gender" UniqueName="gender" DataField="gender"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
                <td>
                    <asp:HiddenField ID="hfSelGrpID" runat="server" />
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        function ucClaimsAccumSearch() {
            $find("<%= rtbAccumLastName.ClientID %>").set_value("");
            $find("<%= rtbAccumFirstName.ClientID %>").set_value("");
            $find("<%= rtbAccumSSN.ClientID %>").set_value("");
            $find("<%= rgAccumParties.ClientID %>").clearSelectedItems();
            $find("<%= rdpAccumdob.ClientID %>").set_selectedDate("");
            $find("<%= rwAccumPartySearch.ClientID %>").show();
            AccumPartyEmptyGrid();
        }
        function rgAccumParties_OnCommand(sender, args) {
            BindAccumPartyGrid();
            args.set_cancel(true);
        }
        function AccumselParty(sender, args) {
            $find("<%= rwAccumPartySearch.ClientID %>").close();
            ucClaimsAccumSearchReturn(args.get_item().get_dataItem()["pty_id"], args.get_item().get_dataItem()["first_name"], args.get_item().get_dataItem()["name"], args.get_item().get_dataItem()["gender"], args.get_item().get_dataItem()["fid_ssn"],args.get_item().get_dataItem()["member_id"], args.get_item().get_dataItem()["marital_status"], args.get_item().get_dataItem()["birth_date"]);
        }

        function rbAccumPartyFind_OnClientClicked(sender, args) {
            BindAccumPartyGrid();
        }

        function BindAccumPartyGrid() {
            $find("<%= ralpSelParty.ClientID %>").show("<%= rgAccumParties.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgAccumParties.ClientID %>").get_masterTableView();
            if ($find("<%= rtbAccumLastName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND name like '" + $find("<%= rtbAccumLastName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbAccumFirstName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND first_name like '" + $find("<%= rtbAccumFirstName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbAccumSSN.ClientID %>").get_value() != "") {
                var rtbAccumSSNValue = $find("<%= rtbAccumSSN.ClientID %>").get_value().trim();
                if (rtbAccumSSNValue.charAt(0) == "%" || rtbAccumSSNValue.charAt(rtbAccumSSNValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " AND ( fid_ssn like '" + $find("<%= rtbAccumSSN.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbAccumSSN.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " AND ( fid_ssn like '%" + $find("<%= rtbAccumSSN.ClientID %>").get_value().trim() + "%' OR member_id like '%" + $find("<%= rtbAccumSSN.ClientID %>").get_value().trim() + "%')";
                }
            }
            if ($find("<%= rdpAccumdob.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND birth_date ='" + $find("<%= rdpAccumdob.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            wsClaims.GetAccumSearch(masterTableView.get_sortExpressions().toString(), filterCond, GetAccumPartyListSuccess, GetAccumPartyListFailure);
        }
        function GetAccumPartyListSuccess(partyList) {
            var rgAccumParties = $find("<%= rgAccumParties.ClientID %>").get_masterTableView();
            if (partyList.length > 0) {
                if (partyList[0].ErrMsg == "SUCCESS") {
                    rgAccumParties.set_virtualItemCount(partyList[0].RowCount);
                    rgAccumParties.set_dataSource(partyList);
                    rgAccumParties.dataBind();
                }
                else {
                    alert(partyList[0].ErrMsg);
                }
            }
            else {
                AccumPartyEmptyGrid();
            }
            $find("<%= rwAccumPartySearch.ClientID %>").set_height(document.getElementById("<%= tblAccumPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbAccumSSN.ClientID %>").focus();
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgAccumParties.ClientID %>");
            return false;
        }

        function GetAccumPartyListFailure(result) {
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgAccumParties.ClientID %>");
            alert(result.get_message());
        }

        function AccumPartyEmptyGrid() {
            var rgAccumParties = $find("<%= rgAccumParties.ClientID %>");
            rgAccumParties.get_masterTableView().set_virtualItemCount(0);
            rgAccumParties.get_masterTableView().set_dataSource(new Array());
            rgAccumParties.get_masterTableView().dataBind();
            $find("<%= rwAccumPartySearch.ClientID %>").set_height(document.getElementById("<%= tblAccumPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbAccumSSN.ClientID %>").focus();
        }
    </script>
</telerik:RadScriptBlock>
