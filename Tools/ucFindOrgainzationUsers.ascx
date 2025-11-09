<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFindOrgainzationUsers.ascx.vb"
    Inherits="Tools_ucFindOrgainzationUsers" %>
<telerik:RadAjaxLoadingPanel ID="ralpOrgUsrSearch" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwOrgUsrSearch" runat="server" Title="Users" VisibleStatusbar="false"
    Width="850px" Modal="true" Behaviors="Move,Close" KeepInScreenBounds="true" AutoSize="true">
    <ContentTemplate>
        <table id="tb1OrgUsrSearch" runat="server" width="100%">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td align="left" width="10%">
                                <asp:Label ID="lblUsrNme" runat="server" Text="Username"></asp:Label>
                            </td>
                            <td align="left" width="90%">
                                <telerik:RadTextBox ID="rtbUsrNme" runat="server" onkeydown="return OrgUserKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbUsrFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbUsrFind_OnClientClicked">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUserSearch" runat="server" AllowSorting="true" AutoGenerateColumns="false"
                        Font-Size="8pt" EnableViewState="false" Width="800px">
                        <ClientSettings ClientEvents-OnCommand="rgUserSearch_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgUserSearch_OnRowSelected"
                            ClientEvents-OnGridCreated="rgUserSearch_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ClientDataKeyNames="org_usr_id" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="OrgUsrID" UniqueName="OrgUsrID" DataField="OrgUsrID"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Username" UniqueName="UserName" DataField="UserName"
                                    SortExpression="UserName">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="110px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" UniqueName="LastName" DataField="LastName"
                                    SortExpression="LastName">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="110px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Audit Percent" DataField="AuditPercent" SortExpression="AuditPercent"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Wrap="false" ItemStyle-Width="80px" HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Right">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Audit Dollar Threshold" DataField="AuditDollarThreshold"
                                    SortExpression="AuditDollarThreshold">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbCpySearch" runat="server">
    <script type="text/javascript">

        function rgUserSearch_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }

        function rgUserSearch_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }

        var startPos = "";
        var endPos = "";
        var scrollPos = "";

        function rgUserSearch_OnScroll(sender, args) {
            scrollPos = args.scrollTop;
            var perRecHeight = 25;
            startPos = Math.floor(args.scrollTop / perRecHeight) + 1;
            endPos = startPos + 10;
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "";
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "Scroll Top - " + scrollPos + " | Start - " + startPos + "End - " + endPos;

        }

        function rgUserSearch_OnRowSelected(sender, args) {
            $find("<%= rwOrgUsrSearch.ClientID %>").close();
            ReturnSelectedUser(args.get_item().get_dataItem()["OrgUsrID"]);
        }

        function rbUsrFind_OnClientClicked(sender, args) {
            BindPartyGrid();
            return false;
        }

        function ucFindOrgainzationUsers() {
            $find("<%= rtbUsrNme.ClientID %>").set_value("");
            $find("<%= rwOrgUsrSearch.ClientID %>").show();
            EmptyGrid();
        }

        function BindPartyGrid() {
            $find("<%= ralpOrgUsrSearch.ClientID %>").show("<%= rgUserSearch.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgUserSearch.ClientID %>").get_masterTableView();
            if ($find("<%= rtbUsrNme.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND UserName like '" + $find("<%= rtbUsrNme.ClientID %>").get_value() + "%'";
            }

            pageIndex = masterTableView.get_currentPageIndex();
            wsBackStage.GetOrgUsers(masterTableView.get_sortExpressions().toString(), filterCond, GetOrgUserSuccess, GetOrgUserFailure);
        }
        var pageIndex = "";

        function GetOrgUserSuccess(UserList) {
            var rgUserSearch = $find("<%= rgUserSearch.ClientID %>").get_masterTableView();
            if (UserList.length > 0) {
                if (UserList[0].ErrMsg == "SUCCESS") {
                    rgUserSearch.set_virtualItemCount(UserList[0].RowCount);
                    rgUserSearch.clearSelectedItems();
                    rgUserSearch.set_dataSource(UserList);
                    rgUserSearch.dataBind();
                }
                else {
                    alert(UserList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= rwOrgUsrSearch.ClientID %>").set_height(document.getElementById("<%= tb1OrgUsrSearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbUsrNme.ClientID %>").focus();
            $find("<%= ralpOrgUsrSearch.ClientID %>").hide("<%= rgUserSearch.ClientID %>");
            return false;
        }

        function GetOrgUserFailure(result) {
            $find("<%= ralpOrgUsrSearch.ClientID %>").hide("<%= rgUserSearch.ClientID %>");
            alert("Problem in getting user list. Please contact administrator.");
        }

        function EmptyGrid() {
            $find("<%= rgUserSearch.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgUserSearch.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgUserSearch.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwOrgUsrSearch.ClientID %>").set_height(document.getElementById("<%= tb1OrgUsrSearch.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rtbUsrNme.ClientID %>").focus();
        }

        function OrgUserKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                BindPartyGrid();
            }
        }

    </script>
</telerik:RadScriptBlock>
