<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartySearch.ascx.vb"
    Inherits="ucPartySearch" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<asp:HiddenField ID="hfShowAllParty" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwPartySearch" runat="server" Title="Persons" VisibleStatusbar="false"
    Width="1010px" Height="300px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="rwPartySearch_OnClientClose">
    <ContentTemplate>
        <table id="tblPartySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN/ Member ID: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="145px" MaxLength="12" TabIndex="1"
                        ClientEvents-OnKeyPress="EnterKeyRestrict">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" MaxLength="40"
                        TabIndex="2" ClientEvents-OnKeyPress="EnterKeyRestrict">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                        TabIndex="3" ClientEvents-OnKeyPress="EnterKeyRestrict">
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
                <td>
                    <asp:Label ID="lblDOB" runat="server" Text="DOB:"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" MaxDate="01-01-3000"
                        MinDate="01-01-1800">
                        <DateInput ID="diDob" runat="server" TabIndex="4" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                        ClientEvents-OnKeyPress="EnterKeyRestrict">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblStuID" runat="server" Text="Student ID: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbStudentID" runat="server" Width="150px" Enabled="false"
                        MaxLength="20" ClientEvents-OnKeyPress="EnterKeyRestrict" TabIndex="6">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbPartyFind_OnClientClicked" TabIndex="7">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                        TabIndex="8" OnClientClicked="rbClear_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="true"
                        Width="970px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
                        PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                        <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" ClientEvents-OnRowDataBound="rgParties_OnRowDataBound"
                            Selecting-AllowRowSelect="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true"
                            ClientEvents-OnRowSelected="selParty">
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
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" UniqueName="SSN">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-VerticalAlign="Bottom" ItemStyle-Wrap="false" UniqueName="member_id">
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" UniqueName="FirstName">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="40px" ItemStyle-Width="40px" UniqueName="MI">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" DataField="LastName" SortExpression="LastName"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" UniqueName="LastName">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="60px"
                                    ItemStyle-Width="60px" UniqueName="Suffix">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" UniqueName="DOB">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group Num" DataField="grp_num" SortExpression="grp_num"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                    ItemStyle-Width="90px" UniqueName="grp_num">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="150px" UniqueName="name"
                                    ItemStyle-Width="150px">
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
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">

        function ucPartySearch() {
            ClearPartyGridControls();
            PartyEmptyGrid();
        }

        function ClearPartyGridControls() {
            $find("<%= rtbLastName.ClientID %>").set_value("");
            $find("<%= rtbFirstName.ClientID %>").set_value("");
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
            $find("<%= rtbStudentID.ClientID %>").set_value("");
            $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
            $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearItems();
            $find("<%= rgParties.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rwPartySearch.ClientID %>").show();
        }

        function rgParties_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }

        function selParty(sender, args) {
            if (args.get_item().get_dataItem()["Stu_Flag"] == "Y") {
                ucPartySearchReturn(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["Stu_Flag"], args.get_item().get_dataItem()["stu_id"], args.get_item().get_dataItem()["Student_id"]);
            }
            else {
                ucPartySearchReturn(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["Stu_Flag"])
            }
            $find("<%= rwPartySearch.ClientID %>").close();
        }

        function rbPartyFind_OnClientClicked(sender, args) {                  
            BindPartyGrid();
        }

        function BindPartyGrid() {                    
            $find("<%= ralpSelParty.ClientID %>").show("<%= rgParties.ClientID %>");
            var filterCond = "";
            var GrpId = "";
            var masterTableView = $find("<%= rgParties.ClientID %>").get_masterTableView();
                        
            if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND LastName like '" + $find("<%= rtbLastName.ClientID %>").get_value().replace("'", "''").trim() + "%'";
            }
            if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND FirstName like '" + $find("<%= rtbFirstName.ClientID %>").get_value().replace("'", "''").trim() + "%'";
            }
            if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
             //   filterCond = filterCond + " AND SSN like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%'";              
                var rtbSSNValue = $find("<%= rtbSSN.ClientID %>").get_value().trim();

                if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " AND ( SSN like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " AND ( SSN like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%' OR member_id like '%"+$find("<%= rtbSSN.ClientID %>").get_value().trim()+"%')";
                }                 
            }

            if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                GrpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
            }

            if ($find("<%= rdpDOB.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND DOB like '" + $find("<%= rdpDOB.ClientID %>").get_selectedDate().format("dd-MMM-yy").trim() + "%'";
            }

            if ($find("<%= rtbStudentID.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND student_id like '" + $find("<%= rtbStudentID.ClientID %>").get_value().trim() + "%'";
            }

            wsBackStage.GetPartyList(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, GrpId, document.getElementById("<%= hfShowAllParty.ClientID %>").value, GetPartyListSuccess, GetPartyListFailure);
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
            var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
            rgParties.set_dataSource(new Array());
            rgParties.set_virtualItemCount(0);
            rgParties.dataBind();
            $find("<%= rwPartySearch.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
        }

        function EnterKeyRestrict(sender, event) {
            if (event.get_keyCode() == 13 || event.get_keyCode() == 10) {
                sender.set_value(sender.get_textBoxValue());
                $find("<%= rbPartyFind.ClientID %>").click();
                event.set_cancel(true);
            }
        }

        function rcbGroupSearch_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));                    
                }
                if (args.get_domEvent().keyCode == 13 || args.get_domEvent().keyCode == 10) {                   
                    sender.set_value(sender.get_highlightedItem().get_value());
                    $find("<%= rbPartyFind.ClientID %>").click();
                }
            }
        }
     
        function rbClear_OnClientClicked(sender, args) {
            ClearPartyGridControls();
            PartyEmptyGrid();
        }

        function rwPartySearch_OnClientClose(sender, args) {
            $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
        }

        function rgParties_OnRowDataBound(sender, args) {
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "SSN").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "member_id").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "FirstName").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "MI").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "LastName").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "Suffix").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "DOB").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "grp_num").style.verticalAlign = "Top";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "name").style.verticalAlign = "Top";
        }

    </script>
</telerik:RadScriptBlock>
