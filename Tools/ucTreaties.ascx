<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucTreaties.ascx.vb"
    Inherits="Tools_ucTreaties" %>
<telerik:RadScriptBlock ID="rsbTreaties" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbTreaties_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }        

        function rcbTreaties_OnClientItemsRequested(sender, args) {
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
                            alert("Problem in getting Groups. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbTreaties_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbTreaties_OnClientDropDownClosed(sender, args) {
            if (sender.get_selectedItem() != null)
                sender.set_text(sender.get_highlightedItem().get_text());
        }

        function ucTreaty() {
            var grid = $find("<%= rgTreaty.ClientID %>");
            $find("<%= rtbDesc.ClientID %>").set_value("");
            $find("<%= rdpEffDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
            BindEmptyTreatiesGrid();
            $find("<%= rwTreaty.ClientID %>").show();
        }

        function BindEmptyTreatiesGrid() {
            var rgTreaty = $find("<%= rgTreaty.ClientID %>").get_masterTableView();
            rgTreaty.clearSelectedItems();
            rgTreaty.set_dataSource(new Array());
            rgTreaty.dataBind();
            rgTreaty_OnGridCreated($find("<%= rgTreaty.ClientID %>"), '');
        }

        function rbFindButton_OnClientClicking(sender, args) {
            var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
            var rdpEffDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate();
            var rdpTermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
            if (rtbDesc == "" && rdpEffDate == null && rdpTermDate == null) {
                alert("Please enter Search Condition");
            }
            else
                BindTreatiesGrid();
            args.set_cancel(true);
        }

        function BindTreatiesGrid() {
            var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
            var rdpEffDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate();
            var rdpTermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
            var sortExpressions = $find("<%= rgTreaty.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpression = "";
            if (rtbDesc != "") {
                filterExpression = "AND Description like '" + rtbDesc + "%'";
            }
            if (rdpEffDate != null) {
                filterExpression = filterExpression + "AND EffDate ='" + rdpEffDate.format("MM-dd-yyyy") + "'";
            }
            if (rdpTermDate != null) {
                filterExpression = filterExpression + "AND TermDate ='" + rdpTermDate.format("MM-dd-yyyy") + "'";
            }
            sortExpressionsAsSQL = sortExpressions.toString();
            if (sortExpressionsAsSQL == "")
                sortExpressionsAsSQL = "description, effective_date desc";
            $find("<%= ralpFindTreaty.ClientID %>").show("<%= tblFind.ClientID %>");
            wsBackStage.GetTreatyList(sortExpressionsAsSQL, filterExpression, new Array(), GetTreatiesSuccess, GetTreatyFailure);
            return false;
        }

        function GetTreatiesSuccess(TreatyList) {
            var rgTreaty = $find("<%= rgTreaty.ClientID %>").get_masterTableView();
            if (TreatyList.length > 0) {
                if (TreatyList[0].ErrMsg == "SUCCESS") {
                    rgTreaty.clearSelectedItems();
                    rgTreaty.set_virtualItemCount(TreatyList[0].RowCount);
                    rgTreaty.set_dataSource(TreatyList)
                    rgTreaty.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgTreaty.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }                    
                    rgTreaty_OnGridCreated($find('<%= rgTreaty.ClientID %>'), '');
                }
                else {
                    alert(TreatyList[0].ErrMsg);
                }
            }
            else {
                BindEmptyTreatiesGrid();
            }

            $find("<%= rwTreaty.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwTreaty.ClientID %>").set_width(document.getElementById("<%= rgTreaty.ClientID %>").clientWidth + 30 + "px");
            $find("<%= ralpFindTreaty.ClientID %>").hide("<%= tblFind.ClientID %>");
        }

        function GetTreatyFailure(result) {
            alert(result.get_message());
        }

        function rgTreaty_OnGridCreated(sender, args) {            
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

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                args.set_cancel(true);
            }
        }

        function rgTreaty_OnCommand(sender, args) {
            args.set_cancel(true);
            var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
            var rdpEffDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate();
            var rdpTermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
            if (rtbDesc == "" && rdpEffDate == null && rdpTermDate == null) {
                BindEmptyTreatiesGrid();
            }
            else
                BindTreatiesGrid();
        }

        function rgTreaty_OnRowSelected(sender, args) {           
            ucTreatyReturn($find("<%= rgTreaty.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("TrtyId"));
            $find("<%= rcbTreaties.ClientID %>").set_text(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("Description").innerHTML.trim());
            $find("<%= rwTreaty.ClientID %>").close();
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbTreaties" runat="server" AppendDataBoundItems="true"
    EmptyMessage="" Width="200px" DropDownWidth="420px" EnableLoadOnDemand="true"
    MarkFirstMatch="true" DataTextField="description" OnClientItemsRequesting="rcbTreaties_OnClientItemsRequesting"
    OnClientKeyPressing="rcbTreaties_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbTreaties_OnClientItemsRequested"
    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
    <HeaderTemplate>
        <table style="table-layout:fixed;">
            <tr>
                <td align="left" style="width: 200px">
                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                </td>
                <td align="left" style="width: 110px">
                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                </td>
                <td align="left">
                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
            <table style="table-layout:fixed;">
                <tr>
                    <td align="left" style="width:200px; vertical-align:top">
                    #= Text #
                    </td>
                    <td align="left" style="width:110px; vertical-align:top">
                    #= Attributes.effDate #     
                    </td>
                    <td align="left" style="vertical-align:top">
                    #= Attributes.termDate #     
                    </td>                                                                                              
                </tr>
            </table>
    </ClientItemTemplate>
    <WebServiceSettings Path="~/wsAccount.asmx" Method="GetTreaties">
    </WebServiceSettings>
</telerik:RadComboBox>
<telerik:RadWindow ID="rwTreaty" runat="server" AutoSize="True" Behaviors="Close, Move"
    Modal="True" Title="Treaties" VisibleStatusbar="false" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
            <tr align="center">
                <td style="width: 30px;">
                </td>
                <td style="width: 70px;">
                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                </td>
                <td style="width: 170px;">
                    <telerik:RadTextBox ID="rtbDesc" runat="server" TabIndex="31">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 50px;">
                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                </td>
                <td style="width: 103px;">
                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diEffDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="32">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td style="width: 63px;">
                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                </td>
                <td style="width: 100px;">
                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diTermDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="33">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                </td>
            </tr>
            <tr align="center">
                <td colspan="8">
                    <telerik:RadButton ID="rbFindButton" Text="Find Treaty" runat="server" OnClientClicking="rbFindButton_OnClientClicking" TabIndex="34">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="8">
                    <telerik:RadGrid ID="rgTreaty" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                        Width="670px" AllowMultiRowSelection="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgTreaty_OnCommand" ClientEvents-OnRowSelected="rgTreaty_OnRowSelected"
                            ClientEvents-OnGridCreated="rgTreaty_OnGridCreated">
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                            TableLayout="Auto" ClientDataKeyNames="TrtyId" DataKeyNames="TrtyId" Width="650px">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                    HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="EffDate" FilterControlAltText="Filter EffDate column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Eff Date"
                                    SortExpression="EffDate" UniqueName="EffDate" DataFormatString="{0:MM/dd/yyyy}">
                                    <HeaderStyle Width="120px" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="TermDate" FilterControlAltText="Filter TermDate column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Term Date"
                                    SortExpression="TermDate" UniqueName="TermDate" DataFormatString="{0:MM/dd/yyyy}">
                                    <HeaderStyle Width="120px" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Center" />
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
                    <telerik:RadAjaxLoadingPanel ID="ralpFindTreaty" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
