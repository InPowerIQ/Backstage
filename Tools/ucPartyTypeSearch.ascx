<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartyTypeSearch.ascx.vb"
    Inherits="ucPartyTypeSearch" %>
<telerik:RadAjaxLoadingPanel ID="ralpProviderSearch" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfPtyType" runat="server" />
<asp:HiddenField ID="hfPgName" runat="server" />
<telerik:RadWindow ID="rwProviderSearch" runat="server" Title="Providers" VisibleStatusbar="false"
    Width="700px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="rwProviderSearch_OnClientClose">
    <ContentTemplate>
        <table id="tblProviderSearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="TIN/SSN/Member ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSsn" runat="server" Width="145px" TabIndex="1" onkeydown="return PartyTypeTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblname" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="145px" Wrap="false" TabIndex="2"
                        onkeydown="return PartyTypeTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFrstName" runat="server" Width="145px" TabIndex="3" onkeydown="return PartyTypeTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblNPI" runat="server" Text="NPI Number : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbNpi" runat="server" Width="150px" TabIndex="4" onkeydown="return PartyTypeTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadDatePicker ID="rdpdob" runat="server" Width="120px" Culture="en-US" MaxDate="01-01-3000"
                        MinDate="01-01-1800">
                        <DateInput ID="diDob" runat="server" TabIndex="4" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            onkeydown="return PartyTypeTextBoxKeyPress(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblPtyID" runat="server" Text="Pty ID :"></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbPtyId" runat="server" Width="145px" TabIndex="5"
                        NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" onkeydown="return PartyTypeTextBoxKeyPress(this,event);">
                    </telerik:RadNumericTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPartyProviderFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbPartyProviderFind_OnClientClicked" TabIndex="6">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgPartyProviders" runat="server" AllowSorting="true" AllowPaging="true"
                        Width="650px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
                        PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                        <ClientSettings ClientEvents-OnCommand="rgPartyProviders_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selectedParty"
                            ClientEvents-OnGridCreated="rgPartyProviders_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="TIN/SSN" DataField="SSN" SortExpression="SSN"
                                    UniqueName="SSN" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>                                
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" UniqueName="Patient_SSN"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Member ID" DataField="Member_Id" SortExpression="Member_Id"
                                    UniqueName="Member_Id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" DataField="LastName" SortExpression="LastName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="NPI Number" DataField="NPI" SortExpression="NPI"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" UniqueName="NPINumber">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="PtyID" UniqueName="PtyID" DataField="PtyID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" UniqueName="pty_name" DataField="pty_name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" UniqueName="pty_info" DataField="pty_info"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB"
                                    UniqueName="dob" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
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
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbProviderSearch" runat="server">
    <script type="text/javascript">

        function ucPartyTypeSearch(pgName) {
            document.getElementById("<%=hfPgName.ClientID %>").value = pgName;
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rtbFrstName.ClientID %>").set_value("");
            $find("<%= rtbSsn.ClientID %>").set_value("");
            $find("<%= rtbNpi.ClientID %>").set_value("");
            $find("<%= rntbPtyId.ClientID %>").set_value("");
            $find("<%= rdpdob.ClientID %>").set_selectedDate("");
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().clearSelectedItems();
            if (document.getElementById('<%= hfPtyType.ClientID%>').value == "INS") {
                $find("<%= rwProviderSearch.ClientID %>").set_title('Patient');
                document.getElementById("<%= lblNPI.ClientID%>").innerHTML = 'DOB :';
                $find("<%= rtbNpi.ClientID %>").set_visible(false);
                document.getElementById("<%= lblPtyID.ClientID%>").style.display = "none";
                $find("<%= rntbPtyId.ClientID%>").set_visible(false);
                $find("<%= rdpdob.ClientID%>").set_visible(true);
                var radGrid = $find('<%= rgPartyProviders.ClientID %>');
                var table = radGrid.get_masterTableView();
                var NPINumber = table.getColumnByUniqueName("NPINumber");
                var PtyID = table.getColumnByUniqueName("PtyID");
                var LastName = table.getColumnByUniqueName("LastName");
                var FirstName = table.getColumnByUniqueName("FirstName");
                var pty_info = table.getColumnByUniqueName("pty_info");
                var pty_name = table.getColumnByUniqueName("pty_name");
                var dob = table.getColumnByUniqueName("dob");
                var gender = table.getColumnByUniqueName("gender");
                var Patient_SSN = table.getColumnByUniqueName("Patient_SSN");
                var SSN = table.getColumnByUniqueName("SSN");        
                var MemberID = table.getColumnByUniqueName("Member_Id")
                if (document.getElementById("<%=hfPgName.ClientID %>").value == "Accident") {
                    table.hideColumn(NPINumber.get_element().cellIndex);
                    table.hideColumn(PtyID.get_element().cellIndex);
                    table.hideColumn(LastName.get_element().cellIndex);
                    table.hideColumn(FirstName.get_element().cellIndex);
                    table.hideColumn(pty_info.get_element().cellIndex);
                    table.hideColumn(Patient_SSN.get_element().cellIndex);                    
                }
                else if (document.getElementById("<%=hfPgName.ClientID %>").value == "InboundRMI") {
                    document.getElementById("<%= lblSSN.ClientID%>").innerHTML = "SSN/Member ID:";
                    table.hideColumn(NPINumber.get_element().cellIndex);
                    table.hideColumn(PtyID.get_element().cellIndex);
                    table.hideColumn(LastName.get_element().cellIndex);
                    table.hideColumn(FirstName.get_element().cellIndex);
                    table.hideColumn(pty_name.get_element().cellIndex);
                    table.hideColumn(dob.get_element().cellIndex);
                    table.hideColumn(gender.get_element().cellIndex);
                    table.hideColumn(SSN.get_element().cellIndex);                    
                }
            }

            else if (document.getElementById('<%= hfPtyType.ClientID %>').value == "PRO") {
                document.getElementById("<%= lblNPI.ClientID%>").innerHTML = 'NPI Number :';
                $find("<%= rdpdob.ClientID %>").set_visible(false);
                table.hideColumn(dob.get_element().cellIndex);
                table.hideColumn(pty_name.get_element().cellIndex);
                table.hideColumn(pty_info.get_element().cellIndex);
                table.hideColumn(Patient_SSN.get_element().cellIndex);
            }

            $find("<%= rwProviderSearch.ClientID %>").show();
            PartyTypeEmptyGrid();
        }

        function rgPartyProviders_OnCommand(sender, args) {
            BindPartyProviderGrid();
            args.set_cancel(true);
        }

        function rgPartyProviders_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }


        function selectedParty(sender, args) {

            if (document.getElementById("<%=hfPgName.ClientID %>").value == "Provider") {
                ReturnSelectedParty(args.get_item().get_dataItem()["PtyID"]);
            }
            else if (document.getElementById("<%=hfPgName.ClientID %>").value == "ucProviderAffiliations") {
                ReturnSelectedPtyAffiliation(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["SSN"], args.get_item().get_dataItem()["LastName"]);
            }
            else if (document.getElementById("<%=hfPgName.ClientID %>").value == "Accident") {
                ReturnSelectedParty(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["SSN"], args.get_item().get_dataItem()["LastName"], args.get_item().get_dataItem()["FirstName"], args.get_item().get_dataItem()["middle_initial"], args.get_item().get_dataItem()["DOB"], args.get_item().get_dataItem()["gender"], args.get_item().get_dataItem()["marital_status"], args.get_item().get_dataItem()["pty_name"],args.get_item().get_dataItem()["Member_Id"]);
            }
            else if (document.getElementById("<%=hfPgName.ClientID %>").value == "InboundRMI") {
                ReturnSelectedParty(args.get_item().get_dataItem()["PtyID"], args.get_item().get_dataItem()["SSN"],args.get_item().get_dataItem()["Member_Id"], args.get_item().get_dataItem()["LastName"], args.get_item().get_dataItem()["FirstName"], args.get_item().get_dataItem()["middle_initial"], args.get_item().get_dataItem()["DOB"], args.get_item().get_dataItem()["gender"], args.get_item().get_dataItem()["marital_status"], args.get_item().get_dataItem()["pty_name"], args.get_item().get_dataItem()["pty_info"]);
            }
            $find("<%= rwProviderSearch.ClientID %>").close();
        }

        function rbPartyProviderFind_OnClientClicked(sender, args) {
            BindPartyProviderGrid();
        }

        function BindPartyProviderGrid() {

            $find("<%= ralpProviderSearch.ClientID %>").show("<%= rgPartyProviders.ClientID %>");
            var FilterCond = "";
            var masterTableView = $find("<%= rgPartyProviders.ClientID %>").get_masterTableView();

            var ptytype = document.getElementById("<%=hfPtyType.ClientID%>").value;

            if ($find("<%= rtbSsn.ClientID %>").get_value() != "") {                     
                var rtbSsnValue = $find("<%= rtbSsn.ClientID %>").get_value().trim();

                if (rtbSsnValue.charAt(0) == "%" || rtbSsnValue.charAt(rtbSsnValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    FilterCond = FilterCond + " AND ( SSN like '" + $find("<%= rtbSsn.ClientID %>").get_value().trim() + "' OR Member_Id like '" + $find("<%= rtbSsn.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    FilterCond = FilterCond + " AND ( SSN like '%" + $find("<%= rtbSsn.ClientID %>").get_value().trim() + "%' OR Member_Id like '%"+$find("<%= rtbSsn.ClientID %>").get_value().trim()+"%')";
                }   
            }

            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                FilterCond = FilterCond + " AND LastName like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
            }


            if ($find("<%= rtbFrstName.ClientID %>").get_value() != "") {
                FilterCond = FilterCond + " AND FirstName like '" + $find("<%= rtbFrstName.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbNpi.ClientID %>").get_value() != "") {
                FilterCond = FilterCond + " AND NPI like '" + $find("<%= rtbNpi.ClientID %>").get_value() + "%'";
            }

            if (document.getElementById("<%=hfPtyType.ClientID%>").value == "INS") {
                if ($find("<%= rdpDOB.ClientID %>").get_selectedDate() != null) {
                    FilterCond = FilterCond + " AND DOB = '" + $find("<%= rdpDOB.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                }
            }

            if ($find("<%= rntbPtyId.ClientID %>").get_value() != "") {
                FilterCond = FilterCond + " AND PtyID like '" + $find("<%= rntbPtyId.ClientID %>").get_value() + "%'";
            }


            pageIndex = masterTableView.get_currentPageIndex();
            wsClaims.GetPartyList(masterTableView.get_currentPageIndex(), ptytype, masterTableView.get_sortExpressions().toString(), FilterCond, GetPartyProviderListSuccess, GetPartyProviderListFailure);
        }
        var pageIndex = "";
        function GetPartyProviderListSuccess(providerList) {
            var rgPartyProviders = $find("<%= rgPartyProviders.ClientID %>").get_masterTableView();
            if (providerList.length > 0) {
                if (providerList[0].ErrMsg == "SUCCESS") {
                    rgPartyProviders.set_virtualItemCount(providerList[0].RowCount);
                    rgPartyProviders.set_dataSource(providerList);
                    rgPartyProviders.dataBind();
                }
                else {
                    alert(providerList[0].ErrMsg);
                }
            }
            else {
                PartyTypeEmptyGrid();
            }
            $find("<%= rwProviderSearch.ClientID %>").set_height(document.getElementById("<%= tblProviderSearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbSsn.ClientID %>").focus();
            $find("<%= ralpProviderSearch.ClientID %>").hide("<%= rgPartyProviders.ClientID %>");
            return false;
        }

        function GetPartyProviderListFailure(result) {
            $find("<%= ralpProviderSearch.ClientID %>").hide("<%= rgPartyProviders.ClientID %>");
            alert("Problem in getting party list. Please contact administrator.");
        }

        function PartyTypeEmptyGrid() {
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwProviderSearch.ClientID %>").set_height(document.getElementById("<%= tblProviderSearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbSsn.ClientID %>").focus();
        }


        function rwProviderSearch_OnClientClose(sender, args) {
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPartyProviders.ClientID %>").get_masterTableView().dataBind();
        }

        function PartyTypeTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
            }
        }


    </script>
</telerik:RadScriptBlock>
