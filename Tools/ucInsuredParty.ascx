<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucInsuredParty.ascx.vb"
    Inherits="Tools_ucInsuredParty" %>
<telerik:RadAjaxLoadingPanel ID="ralAccParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfAccGrpId" runat="server" />
<telerik:RadWindow ID="rwAccParty" runat="server" Width="650px" Height="160px" Behaviors="Close,Resize,Move"
    VisibleStatusbar="false" Title="Insured Party" OnClientShow="rwAccParty_OnClientShow">
    <ContentTemplate>
        <table id="tblAccParty" runat="server" width="100%">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN/Member ID"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" TabIndex="81" onkeydown="return OnKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDOB" runat="server">
                        <DateInput ID="DateInput1" DateFormat="MMM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="82" runat="server" onkeydown="return OnKeyPress(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="83" onkeydown="return OnKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblGender" Text="Gender" runat="server"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGender" runat="server" TabIndex="84" onkeydown="return OnKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <telerik:RadButton ID="rbtnPartySeach" Text="Search" runat="server" AutoPostBack="false"
                        OnClientClicked="rbtnPartySeach_OnClientClicked" TabIndex="85">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgAccParty" runat="server" AllowSorting="true" AllowPaging="false"
                        Font-Size="8pt" Width="620px" TabIndex="4">
                        <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selAccParty"
                            Selecting-AllowRowSelect="true" ClientEvents-OnGridCreated="rgAccParty_OnGridCreated"
                            ClientEvents-OnCommand="rgAccParty_OnCommand">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No Party records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="pty_name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="birth_date" SortExpression="birth_date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px"
                                    ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Gender" DataField="gender" SortExpression="gender"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="50px" ItemStyle-Width="50px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock runat="server" ID="rsbAccParty">
    <script type="text/javascript">

        var pageIndex = "";
        function ucInsuredParty(GrpId) {

            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rdpDOB.ClientID %>").set_selectedDate("");
            $find("<%= rtbGender.ClientID %>").set_value("");

            $find("<%= rwAccParty.ClientID %>").show();

            EmptyAccPartyGrid();
        }


        function rbtnPartySeach_OnClientClicked(sender, event) {
            BindPartyGrid();
        }
        function EmptyAccPartyGrid() {
            $find("<%= rgAccParty.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgAccParty.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgAccParty.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwAccParty.ClientID %>").set_height(document.getElementById("<%= tblAccParty.ClientID %>").clientHeight + 50);
            $find("<%= rwAccParty.ClientID %>").set_height(210);
            $find("<%= rgAccParty.ClientID %>").GridDataDiv.style.height = "50px"
            $find("<%= rtbSSN.ClientID %>").focus();

        }

        function rgAccParty_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }


        function BindPartyGrid() {
            $find("<%= ralAccParty.ClientID %>").show("<%= rgAccParty.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgAccParty.ClientID %>").get_masterTableView();
            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND pty_name like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbGender.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND gender like '" + $find("<%= rtbGender.ClientID %>").get_value() + "%'";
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

            if ($find("<%= rdpDOB.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND birth_date = '" + $find("<%= rdpDOB.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }
            masterTableView.clearSelectedItems();
            pageIndex = masterTableView.get_currentPageIndex();
            var GrpId = document.getElementById("<%= hfAccGrpId.clientID%>").value;
            wsClaims.GetAccPartyList(GrpId, masterTableView.get_sortExpressions().toString(), filterCond, GetAccPartySuccess, GetAccPartyFailure);
        }

        function GetAccPartySuccess(FindAccParty) {
            var rgAccParty = $find("<%=  rgAccParty.ClientID %>").get_masterTableView();
            if (FindAccParty.length > 0) {
                if (FindAccParty[0].ErrMsg == "SUCCESS") {
                    rgAccParty.set_virtualItemCount(FindAccParty[0].RowCount);
                    rgAccParty.set_dataSource(FindAccParty);
                    rgAccParty.dataBind();
                }
                else {
                    alert(FindAccParty[0].ErrMsg);
                }
            }
            else {
                EmptyAccPartyGrid();
            }
            rgAccParty_OnGridCreated($find("<%=  rgAccParty.ClientID %>"), '');
            $find("<%= rwAccParty.ClientID %>").set_height(document.getElementById("<%= tblAccParty.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
            $find("<%= ralAccParty.ClientID %>").hide("<%= rgAccParty.ClientID %>");
            return false;
        }

        function GetAccPartyFailure(result) {
            $find("<%= ralAccParty.ClientID %>").hide("<%= rgAccParty.ClientID %>");
            alert(result.get_message());
        }

        function imgAccParty_OnClientClicked(sender, event) {
            BindPartyGrid();
        }

        function selAccParty(sender, args) {
            $find("<%= rwAccParty.ClientID %>").close();
            ucInsuredPartyReturn(args.get_item().get_dataItem()["fid_ssn"], args.get_item().get_dataItem()["pty_id"], args.get_item().get_dataItem()["member_id"]);
        }

        function rgAccParty_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (300 > dataHeight) {
                scrollArea.style.height = dataHeight + 30 + "px";
            }
            else {
                scrollArea.style.height = 300 + "px";
            }
        }

        function OnKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                if (sender.innerHTML != "") {
                    $find("<%= rbtnPartySeach.ClientID %>").click();
                    sender.focus();
                }
                else {
                    EmptyAccPartyGrid();
                    sender.focus();
                }
            }
        }
        function rwAccParty_OnClientShow(sender, args) {
            rgAccParty_OnGridCreated($find("<%=  rgAccParty.ClientID %>"), '');
        }

    </script>
</telerik:RadScriptBlock>
