<%@ Control Language="VB" AutoEventWireup="false" CodeFile="UcClaimsPartySearch.ascx.vb"
    Inherits="Tools_UcClaimsPartySearch" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfPageName" runat="server" />
<telerik:RadWindow ID="rwPartySearch" runat="server" Title="Persons" VisibleStatusbar="false"
    Width="680px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblPartySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN/Member ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="145px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" TabIndex="2">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" TabIndex="3">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblPartyNum" runat="server" Text="Party Num : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPartyNum" runat="server" Width="150px" TabIndex="4">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbPartyFind_OnClientClicked" TabIndex="5">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="635px" Font-Size="8pt" EnableViewState="false" TabIndex="6">
                        <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selParty">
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
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Party Num" DataField="pty_num" SortExpression="pty_num"
                                    UniqueName="pty_num" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="first_name" SortExpression="first_name"
                                    UniqueName="first_name" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="first_name" SortExpression="first_name"
                                    UniqueName="FirstName" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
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
        function ucClaimsPartySearch(hfSelGrpID, PageName) {
            document.getElementById("<%= hfSelGrpID.clientID %>").value = hfSelGrpID;
            $find("<%= rtbLastName.ClientID %>").set_value("");
            $find("<%= rtbFirstName.ClientID %>").set_value("");
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rgParties.ClientID %>").clearSelectedItems();
            $find("<%= rtbPartyNum.ClientID %>").set_value("");
            $find("<%= rwPartySearch.ClientID %>").show();
            document.getElementById("<%= hfPageName.ClientID %>").value = PageName;
            var rgParties = $find('<%= rgParties.ClientID %>').get_masterTableView();
            if (PageName == "ACCUM") {
                rgParties.hideColumn(rgParties.getColumnByUniqueName("first_name").get_element().cellIndex);
                rgParties.hideColumn(rgParties.getColumnByUniqueName("pty_num").get_element().cellIndex);
                $find("<%= rtbPartyNum.ClientID %>").set_visible(false);
                document.getElementById("<%= lblPartyNum.ClientID %>").style.display = "none";
            }
            else {
                rgParties.hideColumn(rgParties.getColumnByUniqueName("FirstName").get_element().cellIndex);
            }
            PartyEmptyGrid();
        }
        function rgParties_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }
        function selParty(sender, args) {
            $find("<%= rwPartySearch.ClientID %>").close();
            ucPartySearchReturn(args.get_item().get_dataItem()["pty_id"], args.get_item().get_dataItem()["fid_ssn"], args.get_item().get_dataItem()["FullName"], args.get_item().get_dataItem()["member_id"]);
        }

        function rbPartyFind_OnClientClicked(sender, args) {
            BindPartyGrid();
        }

        function BindPartyGrid() {
            if ($find("<%= rtbSSN.ClientID%>").get_value() != "") {
                if ($find("<%= rtbSSN.ClientID%>").get_value().length < 4) {
                     alert("Please enter more than three Characters");
                     PartyEmptyGrid();
                     return false;
                 }
            }

             $find("<%= ralpSelParty.ClientID %>").show("<%= rgParties.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgParties.ClientID %>").get_masterTableView();
            if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND name like '" + $find("<%= rtbLastName.ClientID %>").get_value().replace("'", "''") + "%'";
            }
            if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND first_name like '" + $find("<%= rtbFirstName.ClientID %>").get_value().replace("'", "''") + "%'";
            }

            if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
                    
                var rtbSSNValue = $find("<%= rtbSSN.ClientID %>").get_value().trim();

                if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " AND ( fid_ssn like  '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " AND ( fid_ssn like  '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%' OR member_id like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%')";
                }
            }

            if ($find("<%= rtbPartyNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND pty_num like '" + $find("<%= rtbPartyNum.ClientID %>").get_value() + "%'";
            }
            if (document.getElementById("<%= hfPageName.ClientID %>").value == "ACCUM")
                wsClaims.GetSSN(masterTableView.get_sortExpressions().toString(), filterCond, document.getElementById("<%= hfSelGrpID.ClientID %>").value, GetPartyListSuccess, GetPartyListFailure);
            else
                wsClaims.GetClaimsPartySearch(masterTableView.get_sortExpressions().toString(), filterCond, document.getElementById("<%= hfSelGrpID.ClientID %>").value, GetPartyListSuccess, GetPartyListFailure);
        }
        function GetPartyListSuccess(partyList) {
            var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
            if (partyList.length > 0) {
                if (partyList[0].ErrMsg == "SUCCESS") {
                    rgParties.set_virtualItemCount(partyList[0].RowCount);
                    rgParties.set_dataSource(partyList);
                    rgParties.dataBind();
                }
                else {
                    alert(partyList[0].ErrMsg);
                }
            }
            else {
                PartyEmptyGrid();
            }
            $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgParties.ClientID %>");
            return false;
        }

        function GetPartyListFailure(result) {
            $find("<%= ralpSelParty.ClientID %>").hide("<%= rgParties.ClientID %>");
            alert(result.get_message());
        }

        function PartyEmptyGrid() {
            var rgParties = $find("<%= rgParties.ClientID %>");
            rgParties.get_masterTableView().set_virtualItemCount(0);
            rgParties.get_masterTableView().set_dataSource(new Array());
            rgParties.get_masterTableView().dataBind();
            $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
        }
    </script>
</telerik:RadScriptBlock>
