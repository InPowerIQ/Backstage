<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPortalUserLocation.ascx.vb"
    Inherits="Tools_ucPortalUserLocation" %>
<telerik:RadAjaxLoadingPanel ID="rapPortUserLoc" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwPortalUserLocations" runat="server" Title="Portal User Locations"
    VisibleStatusbar="false" Width="660px" Height="220px" Modal="true" EnableShadow="true"
    Opacity="100" Behaviors="Move,Close" KeepInScreenBounds="true" OnClientClose="rwPortalUserLocations_OnClientClose">
    <ContentTemplate>
        <table id="tblPortalUserLocations" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGrpNum" runat="server" Width="145px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLoc" runat="server" Text="Location: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLoc" runat="server" Width="145px" TabIndex="2">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblLocName" runat="server" Text="Location Name: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLocName" runat="server" Width="145px" TabIndex="3">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rtbPrtUserLoc" runat="server" Text="Find  " AutoPostBack="false"
                        OnClientClicking="rtbPrtUserLoc_OnClientClicking" TabIndex="4" Width="60px">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgPortalUserLocation" runat="server" AllowSorting="false" AllowPaging="true"
                        Width="620px" TabIndex="6" PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                        <ClientSettings Selecting-AllowRowSelect="true" Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true"
                            ClientEvents-OnCommand="rgPortalUserLocation_OnCommand" ClientEvents-OnRowSelected="selPortUserLoc">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None" DataKeyNames="replocid"
                            ClientDataKeyNames="replocid,locationCode,locationDesc,GrpNum,GrpName">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" CommandName="RowClick">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Group Num" DataField="GrpNum" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-Width="80px" HeaderStyle-Width="80px"
                                    ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Location Name" DataField="locDesc" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="160px" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    ItemStyle-HorizontalAlign="Left" ItemStyle-Width="160px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Location" DataField="locCode" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-Width="80px" HeaderStyle-Width="80px"
                                    ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridCheckBoxColumn HeaderText="Billable?" DataField="BillableFlag" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-Width="50px" HeaderStyle-Width="50px"
                                    ItemStyle-HorizontalAlign="Center">
                                </telerik:GridCheckBoxColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPortalUserLocations" runat="server">
    <script type="text/javascript">
        function ucPortalUserLocation() {
            $find("<%= rtbGrpNum.ClientID %>").set_value("");
            $find("<%= rtbLoc.ClientID %>").set_value("");
            $find("<%= rtbLocName.ClientID %>").set_value("");
            var rgPortalUserLocation = $find("<%= rgPortalUserLocation.ClientID %>");
            rgPortalUserLocation.get_masterTableView().set_currentPageIndex(0, true);
            rgPortalUserLocation.clearSelectedItems();
            rgPortalUserLocation.get_masterTableView().get_sortExpressions().clear();
            $find("<%= rwPortalUserLocations.ClientID %>").show();
            EmptyGridPortUserLoc();
        }

        function EmptyGridPortUserLoc() {
            $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPortalUserLocations.ClientID %>").set_height(document.getElementById("<%= tblPortalUserLocations.ClientID %>").clientHeight + 50);
            $find("<%= rtbGrpNum.ClientID %>").focus();
        }

        function BindPortUserLocGrid() {         
            $find("<%= rapPortUserLoc.ClientID %>").show("<%= rgPortalUserLocation.ClientID %>");
            var pageIndex = "";
            var filterCond = "";
            var masterTableView = $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView();

            if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND g.grp_num like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbLoc.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND rl.rep_loc_code like '" + $find("<%= rtbLoc.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbLocName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND rl.description like '" + $find("<%= rtbLocName.ClientID %>").get_value() + "%'";
            }

            pageIndex = masterTableView.get_currentPageIndex();
            wsBackStage.GetPortalUserLocation(pageIndex, filterCond, GetPortalUserLocSuccess, GetPortalUserLocFailure);
        }

        function GetPortalUserLocSuccess(portaluserloc) {
            var rgPortalUserLocation = $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView();
            if (portaluserloc.length > 0) {
                if (portaluserloc[0].ErrMsg == "SUCCESS") {
                    rgPortalUserLocation.set_virtualItemCount(portaluserloc[0].RowCount);
                    rgPortalUserLocation.set_dataSource(portaluserloc);
                    rgPortalUserLocation.dataBind();
                }
                else {
                    alert(portaluserloc[0].ErrMsg);
                }
            }
            else {
                EmptyGridPortUserLoc();
            }
            $find("<%= rwPortalUserLocations.ClientID %>").set_height(document.getElementById("<%= tblPortalUserLocations.ClientID %>").clientHeight + 50);
            $find("<%= rtbGrpNum.ClientID %>").focus();
            $find("<%= rapPortUserLoc.ClientID %>").hide("<%= rgPortalUserLocation.ClientID %>");
            return false;

        }

        function GetPortalUserLocFailure(result) {
            $find("<%= rapPortUserLoc.ClientID %>").hide("<%= rgPortalUserLocation.ClientID %>");
            alert("Problem in getting portal users locations. Please contact administrator.");
        }

        function rtbPrtUserLoc_OnClientClicking(sender, args) {
            var grpnum = $find("<%= rtbGrpNum.ClientID%>").get_value();
            var loc = $find("<%= rtbLoc.ClientID%>").get_value();
            var locname = $find("<%= rtbLocName.ClientID%>").get_value();
            if (grpnum == "" && loc == "" && locname == "") {
                args.set_cancel(true);
            }
            else {
                BindPortUserLocGrid();
            }
        }

        function rgPortalUserLocation_OnCommand(sender, args) {
            BindPortUserLocGrid();
            args.set_cancel(true);
        }

        function selPortUserLoc(sender, args) {
            $find("<%= rwPortalUserLocations.ClientID %>").close();
            ucPortalUserLocationReturn(args.getDataKeyValue("replocid"), args.getDataKeyValue("GrpNum"), args.getDataKeyValue("locationCode"), args.getDataKeyValue("locationDesc"), args.getDataKeyValue("GrpName"));

        }

        function rwPortalUserLocations_OnClientClose(sender, args) {
            $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().dataBind();

        }
    </script>
</telerik:RadScriptBlock>
