<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGenInvoice.ascx.vb" Inherits="Tools_ucGenInvoice" %>
<telerik:RadAjaxLoadingPanel ID="ralpGenInvoice" runat="server">
</telerik:RadAjaxLoadingPanel>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<telerik:RadScriptBlock ID="rsbGenInvoice" runat="server">
    <script type="text/javascript">

        function rgAdhocInvoice_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 250;
            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
        }

        function rgAdhocInvoice_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                BindInvoicesGrid();
            }
        }

        function ucSearchGenInvoice() {
            BindInvoicesGrid();
        }

        function EmptyReceiptsGrid() {
            var rgAdhocInvoice = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            rgAdhocInvoice.set_virtualItemCount(0);
            rgAdhocInvoice.set_dataSource(new Array());
            rgAdhocInvoice.dataBind();
            $find("<%= rgAdhocInvoice.ClientID %>").GridDataDiv.style.height = "30px"
            $find("<%= rwAdhocInvoice.ClientID %>").set_height(170);
            $find("<%=rwAdhocInvoice.ClientID %>").show();
        }

        function rbInvFind_OnClientClicked(sender, args) {
            BindInvoicesGrid();
        }

        function BindInvoicesGrid() {
            var masterTableView = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            var filterCond = "";

            $find("<%=ralpGenInvoice.ClientID %>").show("<%=tblReceipts.ClientID %>");
            if ($telerik.findElement($find("<%= rgAdhocInvoice.ClientID %>").get_element(), "cbShowCancelled").checked == true) {
                var flag = "Y";
            }
            else {
                var flag = "N";
            }
            if ($find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND invoice_date  = '" + $find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
            }
            if ($find("<%= rtbInvoiceNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND adh_inv_hdr_id = '" + $find("<%= rtbInvoiceNum.ClientID %>").get_value() + "'";
            }
            if ($find("<%= rcbAdhTypeCode.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND EXISTS ( SELECT 1 FROM adhoc_invoice_dtls aid WHERE aid.adh_inv_hdr_id = q.adh_inv_hdr_id AND aid.adh_inv_det_typ_id = " + $find("<%= rcbAdhTypeCode.ClientID %>").get_value() + " ) " ;
            }
            if ($find("<%= ucAdhocGrpForGrid.ClientID %>" + "_rcbGroup").get_text() != "") {
                filterCond = filterCond + " AND grp_name = '" + $find("<%= ucAdhocGrpForGrid.ClientID %>" + "_rcbGroup").get_highlightedItem().get_attributes().getAttribute("name") + "'";
            }
            if ($find("<%= rntbInvAmount.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND invoice_amount = '" + $find("<%= rntbInvAmount.ClientID %>").get_value() + "'";
            }
            wsAdhocInvoice.GetAdhocGenInvoices(flag, masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetInvoicesListSuccess, GetInvoicesListFailure);
        }

        function GetInvoicesListSuccess(recpInvList) {
            var rgAdhocInvoice = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            rgAdhocInvoice.clearSelectedItems();
            if (recpInvList.length > 0) {
                if (recpInvList[0].ErrMsg == "SUCCESS") {
                    rgAdhocInvoice.set_virtualItemCount(recpInvList[0].RowCount);
                    rgAdhocInvoice.set_dataSource(recpInvList)
                    rgAdhocInvoice.dataBind();
                }
                else {
                    alert(recpInvList[0].ErrMsg);
                }
            }
            else {
                EmptyReceiptsGrid();
            }
            rgAdhocInvoice_OnGridCreated($find("<%= rgAdhocInvoice.ClientID %>"), '');
            $find("<%=rwAdhocInvoice.ClientID %>").show();
            $find("<%= rwAdhocInvoice.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50);
            $telerik.findControl(document, "rtbInvoiceNum").focus();
            $find("<%=ralpGenInvoice.ClientID %>").hide("<%=tblReceipts.ClientID %>");
        }

        function GetInvoicesListFailure(result) {
            $find("<%=ralpGenInvoice.ClientID %>").hide("<%=tblReceipts.ClientID %>");
            alert(result.get_message());
        }


        function EmptyAdhocInvoicesGrid() {
            var rgAdhocInvoice = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            rgAdhocInvoice.set_virtualItemCount(0);
            rgAdhocInvoice.set_dataSource(new Array());
            rgAdhocInvoice.dataBind();
            $find("<%= rwAdhocInvoice.ClientID %>").set_height(170);
            $find("<%= rgAdhocInvoice.ClientID %>").GridDataDiv.style.height = "30px"
            $find("<%= rwAdhocInvoice.ClientID %>").show();
        }

        function rwAdhocInvoice_OnClientShow(sender, args) {
            rgAdhocInvoice_OnGridCreated($find("<%= rgAdhocInvoice.ClientID %>"), '');
        }

        function rwAdhocInvoice_OnClientClose(sender, args) {
            $find("<%= rdpInvRecpDate.ClientID %>").set_selectedDate(null);
            $find("<%= rtbInvoiceNum.ClientID %>").set_value("");
            $find("<%= ucAdhocGrpForGrid.ClientID %>" + "_rcbGroup").set_text("");
            $find("<%= ucAdhocGrpForGrid.ClientID %>" + "_rcbGroup").clearItems();
            $find("<%= rntbInvAmount.ClientID %>").set_value("");
            $telerik.findElement($find("<%= rgAdhocInvoice.ClientID %>").get_element(), "cbShowCancelled").checked = false;
            $find("<%= rcbAdhTypeCode.ClientID %>").set_value("");
            $find("<%= rcbAdhTypeCode.ClientID %>").set_text("");
            $find("<%= rcbAdhTypeCode.ClientID %>").clearSelection();
            $find("<%= rcbAdhTypeCode.ClientID %>").clearItems();
        }

        function TextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                if (sender.innerHTML != "") {
                    $find("<%=rbInvFind.ClientID %>").click();
                    sender.focus();
                }
                else {
                    EmptyAdhocInvoicesGrid();
                    sender.focus();
                }
            }
        }

        function rgAdhocInvoice_OnRowSelected(sender, args) {
            document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("invoice_number").innerHTML.trim();
            $find('<%= rwAdhocInvoice.ClientID %>').close();
            var grpID = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("grp_id").innerHTML.trim();
            var grpnum = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("grp_num").innerHTML.trim();
            var CompID = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("Comp_ID").innerHTML.trim();
            var companyName = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("company_name").innerHTML.trim();
            var grpName = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("grp_name").innerHTML.trim();
            var invoiceDate = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("invoice_date").innerHTML.trim();
            var status = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("status").innerHTML.trim();
            var attentionTo = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("attention_to").innerText;
            var mailingAddress = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("mailing_address").innerText;
            var accountManager = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("account_manager").innerText;
            var cancelReason = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("cancel_reason").innerText;
            var AppAmtCnt = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("AppAmtCnt").innerText;
            AdhocInvoiceViewReturn(document.getElementById("<%= hfAdhocInvHdrID.ClientID %>").value, companyName, grpName, invoiceDate, status, grpID, grpnum, CompID, attentionTo, mailingAddress, accountManager, cancelReason, AppAmtCnt);
        }

        function cbShowCancelled_onclick(sender) {
            BindInvoicesGrid();
        }

        function rcbAdhTypeCode_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["match"] = sender.get_text();
        }

        function rcbAdhTypeCode_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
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
                    if (sender.get_items.getItem(0).get_text() == "Error") {
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItems(0).get_attributes().getAttribute("ErrMsg"))
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbAdhTypeCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.findItemByValue(sender.get_highlightedItem().get_value()).select();
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow runat="server" ID="rwAdhocInvoice" Title="Select Invoice " AutoSize="true" Width="1000px"
    VisibleStatusbar="false" Modal="true" ReloadOnShow="true" ViewStateMode="Enabled"
    Behaviors="Move,Close" OnClientShow="rwAdhocInvoice_OnClientShow" OnClientClose="rwAdhocInvoice_OnClientClose">
    <ContentTemplate>
        <table id="tblReceipts" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblRwInvoice" runat="server" Text="Invoice #">
                                </asp:Label>
                            </td>
                            <td style="width: 5px"></td>
                            <td>
                                <telerik:RadTextBox ID="rtbInvoiceNum" runat="server" Width="130px" MaxLength="10" onkeydown="return TextBoxKeyPress(this, event);"
                                    Wrap="false">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblRecpDate" runat="server" Text="Invoice Date">
                                </asp:Label>
                            </td>
                            <td style="width: 1px"></td>
                            <td>
                                <telerik:RadDatePicker ID="rdpInvRecpDate" runat="server" Width="120px">
                                    <DateInput ID="diRdpInvDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="return TextBoxKeyPress(this, event);">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td style="width: 15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblAmount" runat="server" Text="Invoice Amount">
                                </asp:Label>
                            </td>
                            <td style="width: 5px"></td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbInvAmount" runat="server" Width="100px" onkeydown="return TextBoxKeyPress(this, event);"
                                    Wrap="false">
                                </telerik:RadNumericTextBox>
                            </td>
                             <td style="width: 15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblTypeCode" runat="server" Text="Adhoc Type Code"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbAdhTypeCode" runat="server" EnableLoadOnDemand="true"
                                    AppendDataBoundItems="true" DropDownWidth="500px" EmptyMessage="Select" Width="140px"
                                    AutoPostBack="false" OnClientItemsRequesting="rcbAdhTypeCode_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbAdhTypeCode_OnClientItemsRequested" OnClientKeyPressing="rcbAdhTypeCode_OnClientKeyPressing"
                                    DataTextField="adh_inv_det_typ_code" DataValueField="adh_inv_det_typ_id" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px; vertical-align: top" align="left">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td style="vertical-align: top; width: 250px" align="left">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 150px; vertical-align:top" >
                                                    #= Text #
                                                </td>                                                          
                                                <td style="vertical-align: top; width: 250px" align="left">
                                                    #= Attributes.description #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="AdhocGenInvoice.aspx" Method="GetAdhocTypeCode">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblGroupname" runat="server" Text="Group #"></asp:Label>
                            </td>
                            <td style="width: 5px"></td>
                            <td>
                                <UC:ucGroupForGrid ID="ucAdhocGrpForGrid" runat="server" />
                            </td>
                            <td style="width: 15px"></td>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbInvFind" runat="server" OnClientClicked="rbInvFind_OnClientClicked"
                                    AutoPostBack="false" Text="Find" Wrap="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgAdhocInvoice" runat="server" GridLines="None" Width="1200" GroupPanelPosition="Top" PageSize="100"
                                    AllowPaging="true" AllowSorting="true">
                                    <PagerStyle AlwaysVisible="true" PageButtonCount="5"></PagerStyle>
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnRowSelected="rgAdhocInvoice_OnRowSelected" OnCommand="rgAdhocInvoice_OnCommand" OnGridCreated="rgAdhocInvoice_OnGridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="account_manager,cancel_reason">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Invoice records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblAdhocInvoice" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:CheckBox ID="cbShowCancelled" runat="server" Text="Show Cancelled" onclick="return cbShowCancelled_onclick(this)"></asp:CheckBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                <ItemStyle HorizontalAlign="Center" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="company_name" FilterControlAltText="Filter company_name column"
                                                SortExpression="company_name " HeaderText="Company Name" UniqueName="company_name">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="150px" HorizontalAlign="left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                                HeaderText="Group Name" SortExpression="grp_name" UniqueName="grp_name">
                                                <HeaderStyle Width="190px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="190px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="invoice_number" FilterControlAltText="Filter invoice_number column"
                                                HeaderText="Invoice #" SortExpression="adh_inv_hdr_id" UniqueName="invoice_number">
                                                <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="invoice_date" FilterControlAltText="Filter invoice_date column"
                                                HeaderText="Invoice Date" SortExpression="invoice_date" UniqueName="invoice_date">
                                                <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="invoice_amount" FilterControlAltText="Filter invoice_amount column"
                                                HeaderText="Invoice Amount" SortExpression="invoice_amount" UniqueName="invoice_amount">
                                                <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="adh_inv_det_typ_code" FilterControlAltText="Filter adh_inv_det_typ_code column"
                                                SortExpression="adh_inv_det_typ_code" HeaderText="Adhoc type Code" UniqueName="adh_inv_det_typ_code">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                HeaderText="Status" SortExpression="status" UniqueName="status">
                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="attention_to" FilterControlAltText="Filter attention_to column"
                                                HeaderText="Attention To" SortExpression="attention_to" UniqueName="attention_to" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="mailing_address" FilterControlAltText="Filter mailing_address column"
                                                HeaderText="Mailing Address" SortExpression="mailing_address" UniqueName="mailing_address" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="account_manager" UniqueName="account_manager" SortExpression="account_manager"
                                                FilterControlAltText="Filter account_manager column" HeaderText="account_manager" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="cancel_reason" UniqueName="cancel_reason" SortExpression="cancel_reason"
                                                FilterControlAltText="Filter cancel_reason column" HeaderText="cancel_reason" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_id" FilterControlAltText="Filter grp_id column"
                                                HeaderText="grp_id" SortExpression="grp_id" UniqueName="grp_id" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                HeaderText="grp_num" SortExpression="grp_num" UniqueName="grp_num" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Comp_ID" FilterControlAltText="Filter Comp_ID column"
                                                HeaderText="Comp_ID" SortExpression="Comp_ID" UniqueName="Comp_ID" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="AppAmtCnt" FilterControlAltText="Filter AppAmtCnt column"
                                                HeaderText="AppAmtCnt" SortExpression="AppAmtCnt" UniqueName="AppAmtCnt" Display="false">
                                                <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:HiddenField ID="hfAdhocInvHdrID" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
