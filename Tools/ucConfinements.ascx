<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucConfinements.ascx.vb"
    Inherits="Tools_ucConfinements" %>
<telerik:RadAjaxLoadingPanel ID="ralpConfinements" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwConfinements" runat="server" Title="Confinements" VisibleStatusbar="false"
    Width="790px" Height="320px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblConfinements" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN/ Member ID: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" Width="120px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblname" runat="server" Text="Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="100px" Wrap="false" TabIndex="2"
                        Style='text-transform: uppercase'>
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblAdmissionDate" runat="server" Text="Admission Date : "></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpAdmissionDate" runat="server" Width="100px">
                        <DateInput ID="diAdmissionDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="3" runat="server">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblDischargeDate" runat="server" Text="Discharge Date : "></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDischargeDate" runat="server" Width="100px">
                        <DateInput ID="diDischargeDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="4" runat="server">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblConfCode" runat="server" Text="Conf Code :"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbConfCode" runat="server" Width="100px" TabIndex="5">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbConfinementFind" runat="server" Text="Find" AutoPostBack="false"
                        TabIndex="6" OnClientClicked="rbConfinementFind_OnClientClicked">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgConfinement" runat="server" AllowSorting="true" AllowPaging="false"
                        Width="750px" Font-Size="8pt" EnableViewState="false" TabIndex="7">
                        <ClientSettings ClientEvents-OnCommand="rgConfinement_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selConfinement">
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
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" UniqueName="ssn">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" UniqueName="member_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="pty_name" SortExpression="pty_name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Conf Code" DataField="conf_code" SortExpression="conf_code"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" UniqueName="ConfCode" HeaderStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Admission Date" UniqueName="AdmissionDate" DataField="admission_date"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" SortExpression="admission_date"
                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Discharge Date" UniqueName="discharge_date"
                                    DataField="discharge_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    SortExpression="discharge_date" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="120px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsConfinements" runat="server">
    <script type="text/javascript">
        function ConfinementTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                BindConfinementGrid();
            }
        }

        function ucConfinementsSearch() {
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rdpAdmissionDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpDischargeDate.ClientID %>").set_selectedDate("");
            $find("<%= rtbConfCode.ClientID %>").set_value("");
            $find("<%= rwConfinements.ClientID %>").show();
            ConfinementEmptyGrid();
        }

        function rgConfinement_OnCommand(sender, args) {
            BindConfinementGrid();
            args.set_cancel(true);
        }

        function selConfinement(sender, args) {
            ucConfinementSearchReturn(args.get_item().get_dataItem()["conf_id"], args.get_item().get_dataItem()["patient_pty_id"], args.get_item().get_dataItem()["pty_name"], args.get_item().get_dataItem()["FullName"]);
            $find("<%= rwConfinements.ClientID %>").close();
        }

        function rbConfinementFind_OnClientClicked(sender, args) {
            BindConfinementGrid();
        }

        function BindConfinementGrid() {
            $find("<%= ralpConfinements.ClientID %>").show("<%= rgConfinement.ClientID %>");

            var filterCond = "";
            var masterTableView = $find("<%= rgConfinement.ClientID %>").get_masterTableView();
            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND UPPER(pty_name) like '" + $find("<%= rtbName.ClientID %>").get_value().toUpperCase() + "%'";
            }
            if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
                var rtbSSNValue = $find("<%= rtbSSN.ClientID %>").get_value().trim();
                if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " AND ( fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim().toUpperCase() + "' OR member_id like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim().toUpperCase() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " AND ( fid_ssn like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim().toUpperCase() + "%' OR member_id like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim().toUpperCase() + "%')";
                }
            }
            if ($find("<%= rtbConfCode.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND conf_code like '" + $find("<%= rtbConfCode.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rdpAdmissionDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND admission_date = '" + $find("<%= rdpAdmissionDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            if ($find("<%= rdpDischargeDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND discharge_date = '" + $find("<%= rdpDischargeDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            masterTableView.clearSelectedItems();
            if (filterCond != "") {
                wsClaims.GetConfinementsList(masterTableView.get_sortExpressions().toString(), filterCond, GetConfinementListSuccess, GetConfinementListFailure);
            }
            else {
                ConfinementEmptyGrid();
                $find("<%= ralpConfinements.ClientID %>").hide("<%= rgConfinement.ClientID %>");
            }
        }

        function GetConfinementListSuccess(ConfinementList) {
            var rgConfinement = $find("<%= rgConfinement.ClientID %>").get_masterTableView();
            if (ConfinementList.length > 0) {
                if (ConfinementList[0].ErrMsg == "SUCCESS") {
                    rgConfinement.set_virtualItemCount(ConfinementList[0].RowCount);
                    rgConfinement.set_dataSource(ConfinementList);

                    rgConfinement.dataBind();

                }
                else {
                    alert(ConfinementList[0].ErrMsg);
                }
            }
            else {
                ConfinementEmptyGrid();
            }
            $find("<%= rwConfinements.ClientID %>").set_height(document.getElementById("<%= tblConfinements.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
            $find("<%= ralpConfinements.ClientID %>").hide("<%= rgConfinement.ClientID %>");
            return false;
        }

        function GetConfinementListFailure(result) {
            $find("<%= ralpConfinements.ClientID %>").hide("<%= rgConfinement.ClientID %>");
            alert(result.get_message());
        }

        function ConfinementEmptyGrid() {
            $find("<%= rgConfinement.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgConfinement.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwConfinements.ClientID %>").set_height(document.getElementById("<%= tblConfinements.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
        }

    
    </script>
</telerik:RadScriptBlock>
