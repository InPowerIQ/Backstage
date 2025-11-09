<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPaymentBatches.ascx.vb"
    Inherits="Tools_ucPaymentBatches" %>
<telerik:RadAjaxLoadingPanel ID="ralpPaymentbatch" runat="server">
</telerik:RadAjaxLoadingPanel>
<table id="tblPaymentbatch" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwPaymentBatches" runat="server" Width="700px" Height="400px"
                EnableViewState="false" Modal="true" EnableShadow="true" VisibleStatusbar="false"
                Title="Payment Batches" Opacity="100" KeepInScreenBounds="true" Behaviors="Close,move">
                <ContentTemplate>
                    <table id="tblPartySearch" width="100%" runat="server">
                        <tr style="white-space: nowrap">
                            <td>
                                <asp:Label ID="lblBatchId" runat="server" Text="Payment Batch ID: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="150px" TabIndex="1" onkeydown="return PaymentTextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblBatchName" runat="server" Text="Payment Batch Name: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="200px" TabIndex="2" onkeydown="return PaymentTextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="120px">
                                    <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblProcessDate" runat="server" Text="Process Date: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="120px">
                                    <DateInput ID="diProcessDt" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr >
                            <td colspan="4" align="center" style="padding-top:10px">
                                <telerik:RadButton ID="rbPaybatchFind" runat="server" Text="Find" AutoPostBack="false"
                                    OnClientClicked="rbPaybatchFind_OnClientClicked" TabIndex="5">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                                    TabIndex="6" OnClientClicked="rbClear_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgPaymentBatches" runat="server" AllowSorting="true" AllowPaging="true"
                                    Width="660px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
                                    PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="rgPaymentBatches_OnCommand" OnRowSelected="rgPaymentBatches_OnRowSelected" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="BatchId">
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="SelColumn">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="BatchId" DataType="System.Int32" FilterControlAltText="Filter BatchId column"
                                                HeaderText="Payment Batch ID" ReadOnly="True" AllowSorting="false" SortExpression="BatchId"
                                                UniqueName="BatchId">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatchName" DataType="System.DateTime" FilterControlAltText="Filter BatchName column"
                                                HeaderText="Payment Batch Name" SortExpression="BatchName" AllowSorting="false" UniqueName="BatchName">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter BatchDate column"
                                                HeaderText="Batch Date" SortExpression="BatchDate" AllowSorting="false" UniqueName="BatchDate">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="RecipientType" DataType="System.String" FilterControlAltText="Filter RecipientType column"
                                                HeaderText="Recipient Type" SortExpression="RecipientType" AllowSorting="false"
                                                UniqueName="RecipientType">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ProcessDate" DataType="System.String" FilterControlAltText="Filter ProcessDate column"
                                                HeaderText="Process Date" SortExpression="ProcessDate" AllowSorting="false" UniqueName="ProcessDate">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<telerik:RadScriptBlock ID="rsbPaymentBatch" runat="server">
    <script language="javascript" type="text/javascript">
       
        function ucPaymentBatch() {
            $find("<%= rtbBatchId.ClientID %>").set_value("");
            $find("<%= rtbBatchName.ClientID %>").set_value("");
            $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpProcessDate.ClientID %>").set_selectedDate("");
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rwPaymentBatches.ClientID %>").show();           
            PaymentBatchEmptyGrid();
        }

        function PaymentBatchEmptyGrid() {
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPaymentBatches.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbBatchId.ClientID %>").focus();
        }

        var pageIndex = "";
        var pageSize = "";
        function BindPaymentBatch() {
            $find("<%= ralpPaymentbatch.ClientID %>").show("<%= rgPaymentBatches.ClientID %>");
            var filterCond = "";

            var masterTableView = $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView();
            if ($find("<%= rtbBatchId.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND PayBatchId like '" + $find("<%= rtbBatchId.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbBatchName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND BatchName like '" + $find("<%= rtbBatchName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND BatchDate like '" + new Date($find("<%= rdpBatchDate.ClientID %>").get_selectedDate()).format("dd-MMM-yy") + "%'";
            }
            if ($find("<%= rdpProcessDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND ProcessDate like '" + new Date($find("<%= rdpProcessDate.ClientID %>").get_selectedDate()).format("dd-MMM-yy") + "%'";
            }
            pageSize = masterTableView.get_pageSize();
            pageIndex = masterTableView.get_currentPageIndex();
            wsMailRoom.GetPaymentBatches(pageIndex, pageSize, masterTableView.get_sortExpressions().toString(), filterCond, GetPaymentBatchesSuccess, GetPaymentBatchesFailure);
        }

        function GetPaymentBatchesSuccess(PaymentBatchList) {
            var rgPaymentBatches = $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView();
            if (PaymentBatchList.length > 0) {
                if (PaymentBatchList[0].ErrMsg == "SUCCESS") {
                    rgPaymentBatches.set_virtualItemCount(PaymentBatchList[0].RowCount);
                    rgPaymentBatches.set_dataSource(PaymentBatchList);

                    rgPaymentBatches.dataBind();

                }
                else {
                    alert(PaymentBatchList[0].ErrMsg);
                }
            }
            else {
                PaymentBatchEmptyGrid();
            }
            $find("<%= rwPaymentBatches.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbBatchId.ClientID %>").focus();
            $find("<%= ralpPaymentbatch.ClientID %>").hide("<%= rgPaymentBatches.ClientID %>");
            return false;
        }

        function GetPaymentBatchesFailure(result) {
            $find("<%= ralpPaymentbatch.ClientID %>").hide("<%= rgPaymentBatches.ClientID %>");
            alert("Problem in geting Payment Batches. Please contact administrator.");
        }

        function rwPaymentBatches_OnClientClose(sender, args) {
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().dataBind();
        }

        function rgPaymentBatches_OnRowSelected(sender, args) { 
            ucPaymentBatchReturn(args.get_item().get_dataItem()["BatchId"], args.get_item().get_dataItem()["BatchName"],args.get_item().get_dataItem()["ProcessDate"],args.get_item().get_dataItem()["BatchDate"]); // Added a new dataItem for get a Batch Name - By Siddharth 10-27-2015 //
            $find("<%= rwPaymentBatches.ClientID %>").close();
        }

        function rbPaybatchFind_OnClientClicked(sender, args) {
            BindPaymentBatch();
        }
        function PaymentTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {

            }
        }

        function rbClear_OnClientClicked(sender, args) {
            $find("<%= rtbBatchId.ClientID %>").set_value("");
            $find("<%= rtbBatchName.ClientID %>").set_value("");
            $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpProcessDate.ClientID %>").set_selectedDate("");
            $find("<%= rgPaymentBatches.ClientID %>").get_masterTableView().clearSelectedItems();
            PaymentBatchEmptyGrid();
        }

        function rgPaymentBatches_OnCommand(sender, args) {
            BindPaymentBatch()
            args.set_cancel(true);
        }

    </script>
</telerik:RadScriptBlock>
