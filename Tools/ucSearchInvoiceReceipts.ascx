<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchInvoiceReceipts.ascx.vb"
    Inherits="Tools_ucSearchInvoiceReceipts" %>
<asp:HiddenField ID="hfSelGroupID" runat="server" Value="0" />
<telerik:RadAjaxLoadingPanel ID="ralpSelInvReceipts" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow runat="server" ID="rwInvoiceReceipts" Title="Select Invoice Receipts" AutoSize="true" 
    VisibleStatusbar="false"   Modal="true"  ReloadOnShow="true" ViewStateMode="Enabled" CenterIfModal="false"
     Top="20" Behaviors="Move,Close"  OnClientShow="rwInvoiceReceipts_OnClientShow">
    <ContentTemplate>
        <table id="tblSearchReceipts" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                </asp:Label>
                            </td>
                            <td width="1px">
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpInvRecpDate" runat="server" Width="150px">
                                    <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="return TextBoxKeyPress(this, event);">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td width="15px">
                            </td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblRwDocumentNum" runat="server" Text="Document Number" >
                                </asp:Label>
                            </td>
                            <td width="5px">
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbDocumentNum" runat="server" Width="200px" onkeydown="return TextBoxKeyPress(this, event);"
                                    Wrap="false">
                                </telerik:RadTextBox>
                            </td>
                            <td width="15px">
                            </td>
                            
                                <td colspan="4" align="center">
                                    <telerik:RadButton ID="rbInvFind" runat="server" OnClientClicked="rbInvFind_OnClientClicked"
                                        AutoPostBack="false" Text="Find"  Wrap="false">
                                    </telerik:RadButton>
                                </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td colspan="4">
                                 <telerik:RadGrid ID="rgInvoice" runat="server" GridLines="None" GroupPanelPosition="Top" CellSpacing="-1" PageSize="100"
                                    ResolvedRenderMode="Classic" DataSourceID="sdsSearchInvoicereceipt">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnRowSelected="selInvRec" OnGridCreated="rgInvoice_OnGridCreated" OnCommand="rgInvoice_OnCommand" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <%--<Virtualization EnableVirtualization="true" InitiallyCachedItemsCount="40" LoadingPanelID="ralpSelInvReceipts"
                                            ItemsPerView="40" EnableCurrentPageScrollOnly="true" />--%>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ReceiptID" CommandItemDisplay="None"
                                        DataSourceID="sdsSearchInvoicereceipt">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Receipt records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle HorizontalAlign="center" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridTemplateColumn DataField="ReceiptID" HeaderText="ReceiptID" SortExpression="ReceiptID"
                                                UniqueName="ReceiptID" FilterControlAltText="Filter ReceiptID column" AutoPostBackOnFilter="true"
                                                Display="false">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecepID" runat="server" SkinID="NoBold" Text='<%# Eval("PM_INV_REC_ID") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DOCUMENT_NUMBER" FilterControlAltText="Filter DOCUMENT_NUMBER column"
                                                HeaderText="Document #" SortExpression="DOCUMENT_NUMBER" UniqueName="DOCUMENT_NUMBER"
                                                FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDocNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUMBER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= DOCUMENT_NUMBER #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BATCH_DATE" FilterControlAltText="Filter BATCH_DATE column"
                                                HeaderText="Date" SortExpression="BATCH_DATE" UniqueName="BATCH_DATE" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBchDate" runat="server" SkinID="NoBold" Text='<%# Bind("batch_date","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= BATCH_DATE #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DOCUMENT_TYPE" FilterControlAltText="Filter DOCUMENT_TYPE column"
                                                HeaderText="Document Type" SortExpression="DOCUMENT_TYPE" UniqueName="DOCUMENT_TYPE"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDocType" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= DOCUMENT_TYPE #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                HeaderText="Received Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= AMOUNT #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                                HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblopenAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("OPEN_AMOUNT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= OPEN_AMOUNT #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="APPLIED_AMOUNT" DataType="System.Decimal"
                                                FilterControlAltText="Filter APPLIED_AMOUNT column" HeaderText="Applied Amount"
                                                SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAppAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("APPLIED_AMOUNT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= APPLIED_AMOUNT #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="140px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblMemo" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ClientItemTemplate>
                                                    #= MEMO #
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsSearchInvoicereceipt" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                        pir.document_number
                                            , pir.pm_inv_rec_bch_id  
                                            , pir.document_type
	                                        , pir.amount 
                                            , pir.memo
                                            , pir.pm_inv_rec_id   ReceiptID
	                                        , pirb.batch_date
                                            , pir.pm_inv_rec_id
                                            , (pir.amount - NVL(SUM(pira.APPLIED_AMOUNT), 0))   open_amount
	                                        , NVL(SUM(pira.APPLIED_AMOUNT), 0)	applied_amount
                                FROM 
	                                pm_invoice_receipts pir
	                                JOIN pm_inv_rec_batches pirb ON	(pirb.pm_inv_rec_bch_id = pir.pm_inv_rec_bch_id )
	                                LEFT JOIN pm_inv_rec_applications pira ON ( pira.pm_inv_rec_id = pir.pm_inv_rec_id )
                                WHERE
                                    pir.grp_id = :P_GRP_ID
                                GROUP BY
	                                pir.document_number
                                    , pir.pm_inv_rec_bch_id 
                                    , pir.document_type
	                                , pir.amount
                                    , pir.memo
	                                , pirb.batch_date
                                    , pir.pm_inv_rec_id
                                ORDER BY
	                                pirb.batch_date Desc">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfSelGroupID" Name="P_GRP_ID" DbType="Int32" PropertyName="Value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:Button ID="btnInvoiceReceipt" runat="server" Style="display: none;" />
<div id="divScript" runat="server">
     <telerik:RadScriptBlock ID="rsbSelectInvReceipts" runat="server">
        <script type="text/javascript">
            var browserWinHeight ="400";
            var GroupID;

            function rbInvFind_OnClientClicked(sender, args) {

                BindInvReceiptsGrid();
            }
            function TextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {

                    if (sender.innerHTML != "") {
                        $find("<%=rbInvFind.ClientID %>").click();
                        sender.focus();
                    }
                    else {
                        EmptyInvReceiptsGrid();
                        sender.focus();
                    }

                }
            }


            function ucSearchInvoiceReceipts(grpID) {

                var rdpdate = $find("<%= rdpInvRecpDate.ClientID %>");

                var rtbDoc = $find("<%=rtbDocumentNum.ClientID %>");
                rdpdate.clear();
                rtbDoc.clear();
                document.getElementById("<%= hfSelGroupID.ClientID %>").value = grpID;
                GroupID = grpID;
                document.getElementById("<%=btnInvoiceReceipt.ClientID %>").click();

            }


            function rgInvoice_OnCommand(sender, args) {

                BindReceiptsGrid();
                args.set_cancel(true);
            }

            function selInvRec(sender, args) {

                ucSearchInvoiceReceiptsReturn($telerik.findElement(args.get_item().get_element(), "lblRecepID").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblDocNum").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblBchDate").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblDocType").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblAmount").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblopenAmount").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblAppAmount").innerHTML, $telerik.findElement(args.get_item().get_element(), "lblMemo").innerHTML)

                $find("<%=rwInvoiceReceipts.ClientID %>").close();

            }
           
            function rgInvoice_OnGridCreated(sender, args) {
               
                var scrollArea = $find("<%= rgInvoice.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.5;
               
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgInvoice.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
               
          }
            function GetInvoiceReceiptListSuccess(InvRecpList) {
                var rgInvoice = $find("<%= rgInvoice.ClientID %>").get_masterTableView();

                if (InvRecpList.length > 0) {

                    if (InvRecpList[0].ErrMsg == "SUCCESS") {
                        rgInvoice.set_dataSource(InvRecpList)
                        rgInvoice.dataBind();

                    }
                    else {

                        alert(InvRecpList[0].ErrMsg);
                    }
                }
                else {
                    EmptyInvReceiptsGrid();
                }
                rgInvoice_OnGridCreated($find("<%= rgInvoice.ClientID %>"), '');
                $find("<%=rwInvoiceReceipts.ClientID %>").show();
                $find("<%= rwInvoiceReceipts.ClientID %>").set_height(document.getElementById("<%= tblSearchReceipts.ClientID %>").clientHeight + 50);
                $find("<%= ralpSelInvReceipts.ClientID %>").hide("<%= rgInvoice.ClientID %>")
            }

            function rwInvoiceReceipts_OnClientShow(sender, args) {
                var size = screen.width;
                var width = size * 2 ;
                var height = size / 3;
                sender.setSize(width, height);
                sender.moveTo(height, sender.get_top());
                rgInvoice_OnGridCreated($find("<%= rgInvoice.ClientID %>"), '');
            }

            function BindInvReceiptsGrid() {

                $find("<%= ralpSelInvReceipts.ClientID %>").show("<%= rgInvoice.ClientID %>")
                var filterCond = "";

                var masterTableView = $find("<%= rgInvoice.ClientID %>").get_masterTableView();

                if ($find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate() != null) {

                    filterCond = filterCond + " AND batch_date  = '" + $find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";

                }
                if ($find("<%= rtbDocumentNum.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND document_number like '" + $find("<%= rtbDocumentNum.ClientID %>").get_value() + "%'";
                }

                masterTableView.clearSelectedItems();
                if (filterCond != "") {
                    wsPMSystem.GetInvoiceReceipts(masterTableView.get_sortExpressions().toString(), filterCond, GroupID, GetInvoiceReceiptListSuccess);

                }
                else {
                    EmptyInvReceiptsGrid();
                    $find("<%= ralpSelInvReceipts.ClientID %>").hide("<%= rgInvoice.ClientID %>")

                }
                return false;
            }
            function EmptyInvReceiptsGrid() {

                var rgInvoice = $find("<%= rgInvoice.ClientID %>").get_masterTableView();
                rgInvoice.set_virtualItemCount(0);
                rgInvoice.set_dataSource(new Array());
                rgInvoice.dataBind();
                //                $find("<%= rgInvoice.ClientID %>").get_element().style.height = "50" + "px";
                $find("<%= rgInvoice.ClientID %>").repaint();
                $find("<%= rgInvoice.ClientID %>").GridDataDiv.style.height = "30px"
                $find("<%= rwInvoiceReceipts.ClientID %>").set_height(170);

            }

            function rgInvoice_OnRowDataBound(sender, args) {
                $telerik.findElement(args.get_item().get_element(), "lblBchDate").innerHTML = args.get_dataItem()["batch_date"];
            }


        </script>
    </telerik:RadScriptBlock>
</div>
