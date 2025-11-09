<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucLocationForGrid.ascx.vb"
    Inherits="Tools_ucLocationForGrid" %>
<telerik:RadScriptBlock ID="rsbLocations" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbLocation_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["page_name"] = "COBRA_RECEIPTS";
            args.get_context()["grpID"] = document.getElementById("<%= hfContextGrpID.ClientID %>").value;
        }       

        function rcbLocation_OnClientItemsRequested(sender, args) {            
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {                                   
                    sender.commitChanges();
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (alertFlag == "YES") {
                        alertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Problem in getting Locations. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbLocation_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }        

        //Location search option
        function ucLocation() {
            var rgLocation = $find("<%= rgLocation.ClientID %>");
            $find("<%= rtbLocation.ClientID %>").set_value("");
            $find("<%= rtbLocDesc.ClientID %>").set_value("");
            BindEmptyLocationGrid();
            $find("<%= rwLocation.ClientID %>").show();
            return false;
        }

        function BindEmptyLocationGrid() {
            var rgLocation = $find("<%= rgLocation.ClientID %>").get_masterTableView();
            rgLocation.clearSelectedItems();
            rgLocation.set_dataSource(new Array());
            rgLocation.dataBind();
            rgLocation_OnGridCreated($find("<%= rgLocation.ClientID %>"), '');
        }

        function rbLocFndButton_OnClientClicking(sender, args) {
            var rtbLocation = $find("<%= rtbLocation.ClientID %>").get_value();
            var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>").get_value();
            if (rtbLocation == "" && rtbLocDesc == "") {
                alert("Please enter Search Condition");
            }
            else
                BindLocGrid();
            args.set_cancel(true);
        }

        function BindLocGrid() {            
            var rtbLocation = $find("<%= rtbLocation.ClientID %>").get_value();
            var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>").get_value();
            var sortExpressions = $find("<%= rgLocation.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpression = "";
            if (rtbLocation != "")
                filterExpression = "rl.rep_loc_code like '" + rtbLocation + "%'";
            if (rtbLocDesc != "") {
                if (filterExpression == "")
                    filterExpression = "rl.description like '" + rtbLocDesc + "%'";
                else
                    filterExpression = filterExpression + "AND rl.description like '" + rtbLocDesc + "%'";
            }
            if (filterExpression != "")
                filterExpression = filterExpression + " AND rl.grp_id = " + document.getElementById("<%= hfContextGrpID.ClientID %>").value;
            sortExpressionsAsSQL = sortExpressions.toString();
            $find("<%= ralpLocation.ClientID %>").show("<%= tblFind.ClientID %>");
            wsAccount.GetRepLocList(sortExpressionsAsSQL, filterExpression, GetRepLocListListSuccess, GetRepLocListFailure);
            return false;
        }

        function GetRepLocListListSuccess(ReoLocList) {
            var rgLocation = $find("<%= rgLocation.ClientID %>").get_masterTableView();
            if (ReoLocList.length > 0) {
                if (ReoLocList[0].ErrMsg == "SUCCESS") {
                    rgLocation.clearSelectedItems();
                    rgLocation.set_virtualItemCount(ReoLocList[0].RowCount);
                    rgLocation.set_dataSource(ReoLocList)
                    rgLocation.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgLocation.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }
                    rgLocation_OnGridCreated($find('<%= rgLocation.ClientID %>'), '');
                }
                else {
                    alert(ReoLocList[0].ErrMsg);
                }
            }
            else {
                BindEmptyLocationGrid();
            }

            $find("<%= rwLocation.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwLocation.ClientID %>").set_width(document.getElementById("<%= rgLocation.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpLocation.ClientID %>").hide("<%= tblFind.ClientID %>");
        }

        function GetRepLocListFailure(result) {
            alert(result.get_message());
        }

        function rgLocation_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
            }
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = browserWinHeight / 2;
            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
        }

        function rgLocation_OnCommand(sender, args) {
            args.set_cancel(true);
            var rtbLocation = $find("<%= rtbLocation.ClientID %>").get_value();
            var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>").get_value();
            if (rtbLocation == "" && rtbLocDesc == "") {
                BindEmptyLocationGrid();
            }
            else
                BindLocGrid();
        }

        function rgLocation_OnRowSelected(sender, args) {
            var rcbLocation = $find("<%= rcbLocation.ClientID %>");
            rcbLocation.set_text(args.get_item()._dataItem.rep_loc_code);
            ucLocationReturn($find("<%= rgLocation.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("rep_loc_id"), args.get_item()._dataItem.desc);
            $find("<%= rwLocation.ClientID %>").close();
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbLocation" runat="server" AppendDataBoundItems="true"
    EmptyMessage="" Width="200px" DropDownWidth="370px" EnableLoadOnDemand="true"
    MarkFirstMatch="true" DataTextField="description" OnClientItemsRequesting="rcbLocation_OnClientItemsRequesting"
    OnClientKeyPressing="rcbLocation_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbLocation_OnClientItemsRequested"
    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
    <HeaderTemplate>
        <table>
            <tr>
                <td align="left" style="width: 100px">
                    <asp:Label ID="lblLoc" runat="server" Text="Location"></asp:Label>
                </td>
                <td align="left" style="width: 240px">
                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 100px; vertical-align:top">
                    #= Attributes.rep_loc_code #
                    </td>
                <td align="left" style="width: 240px; vertical-align:top" >
                    #= Attributes.description #     
                    </td>                                                                                                                
                </tr>
            </table>
    </ClientItemTemplate>
    <WebServiceSettings Path="~/wsAccount.asmx" Method="GetReportingLoc">
    </WebServiceSettings>
</telerik:RadComboBox>
<asp:HiddenField ID="hfContextGrpID" runat="server" Value="" />
<telerik:RadWindow ID="rwLocation" runat="server" AutoSize="True" Behaviors="Close, Move"
    Modal="True" Title="Location" VisibleStatusbar="false" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
            <tr>
                <td style="width: 30px;">
                </td>
                <td style="width: 50px;">
                    <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                </td>
                <td style="width: 130px;">
                    <telerik:RadTextBox ID="rtbLocation" runat="server" TabIndex="31" Width="100px">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 70px;">
                    <asp:Label ID="lblLocDescription" runat="server" Text="Description"></asp:Label>
                </td>
                <td style="width: 120px;">
                    <telerik:RadTextBox ID="rtbLocDesc" runat="server" TabIndex="32">
                    </telerik:RadTextBox>
                </td>
                <td>
                </td>
            </tr>
            <tr align="center">
                <td colspan="6">
                    <telerik:RadButton ID="rbLocFndButton" Text="Find" runat="server" OnClientClicking="rbLocFndButton_OnClientClicking" Width="40px"
                        TabIndex="33">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="6">
                    <telerik:RadGrid ID="rgLocation" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                        Width="500px" AllowMultiRowSelection="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgLocation_OnCommand" ClientEvents-OnRowSelected="rgLocation_OnRowSelected"
                            ClientEvents-OnGridCreated="rgLocation_OnGridCreated">
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                            TableLayout="Fixed" ClientDataKeyNames="rep_loc_id" Width="480px">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="rep_loc_code" FilterControlAltText="Filter fee_code column"
                                    HeaderText="Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code">
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="desc" FilterControlAltText="Filter desc column"
                                    HeaderText="Description" SortExpression="description" UniqueName="desc">
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                        <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                        </HeaderContextMenu>
                    </telerik:RadGrid>
                    <telerik:RadAjaxLoadingPanel ID="ralpLocation" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
