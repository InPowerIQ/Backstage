<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAdhocBatches.ascx.vb" Inherits="Tools_ucAdhocReceipts" %>
<telerik:RadAjaxLoadingPanel ID="ralpAdhocInvoice" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbAdhocInvoice" runat="server">
    <script type="text/javascript">       

        function rgAdhocReceiptBatch_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 250;
            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
        }

        function rgAdhocReceiptBatch_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Page" || args.get_commandName() == "Sort") {
                BindReceiptBatchGrid();                
            }
        }

        function rbFindReceiptsBatch_OnClientClicked() {           
            BindReceiptBatchGrid();
        }

        function BindReceiptBatchGrid() {            
            $find("<%= ralpAdhocInvoice.ClientID %>").show("<%= tblReceipts.ClientID %>");
            var masterTableView = $find("<%= rgAdhocReceiptBatch.ClientID %>").get_masterTableView();
            var filterCond = "";
            var masterTableView = $find("<%= rgAdhocReceiptBatch.ClientID %>").get_masterTableView();
            if ($find("<%= rtbRwDescription.ClientID %>").get_value() != "") {
                filterCond = filterCond + "DESCRIPTION like '" + $find("<%= rtbRwDescription.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rdpRecpDate.ClientID %>").get_selectedDate() != "") {
                if (filterCond == "") {
                    if ($find("<%= rdpRecpDate.ClientID %>").get_selectedDate() != null) {
                        filterCond = filterCond + " BatchDate = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy").trim() + " ' ";
                    }
                }
                else {
                    if ($find("<%= rdpRecpDate.ClientID %>").get_selectedDate() != null)
                        filterCond = filterCond + "AND BatchDate = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }
            }           

            wsAdhocInvoice.GetAdhocReceiptBatches(masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetReceiptListSuccess, GetReceiptListFailure);
          
        }

        function GetReceiptListSuccess(RecpList) {           
            var rgAdhocReceiptBatch = $find("<%= rgAdhocReceiptBatch.ClientID %>").get_masterTableView();            
            rgAdhocReceiptBatch.clearSelectedItems();
            if (RecpList.length > 0) {
                if (RecpList[0].ErrMsg == "SUCCESS") {
                    rgAdhocReceiptBatch.set_virtualItemCount(RecpList[0].RowCount);
                    rgAdhocReceiptBatch.set_dataSource(RecpList)
                    rgAdhocReceiptBatch.dataBind();
                }
                else {
                    alert(RecpList[0].ErrMsg);
                }
            }
            else {
                EmptyAdhocReceiptBatchGrid();
            }
            rgAdhocReceiptBatch_OnGridCreated($find("<%= rgAdhocReceiptBatch.ClientID %>"), '');
            $find("<%= ralpAdhocInvoice.ClientID %>").hide("<%= tblReceipts.ClientID %>");
            $find("<%= rwAdhocReceipts.ClientID %>").show();
            $find("<%= rwAdhocReceipts.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50);            
            $find("<%= rdpRecpDate.ClientID %>").get_dateInput().focus();
        }

            function GetReceiptListFailure(result) {
               $find('<%= ralpAdhocInvoice.ClientID %>').hide('<%= rgAdhocReceiptBatch.ClientID %>');
                alert(result.get_message());
            }

        function EmptyAdhocReceiptBatchGrid(sender) {
            var rgAdhocReceiptBatch = $find("<%= rgAdhocReceiptBatch.ClientID %>").get_masterTableView();
            rgAdhocReceiptBatch.set_virtualItemCount(0);
            rgAdhocReceiptBatch.set_dataSource(new Array());
            rgAdhocReceiptBatch.dataBind();
            $find("<%= rgAdhocReceiptBatch.ClientID %>").GridDataDiv.style.height = "30px"
            $find("<%= rwAdhocReceipts.ClientID %>").set_height(170);
            $find("<%=rwAdhocReceipts.ClientID %>").show();
        }

        function ucSearchAdhocInvoiceReceiptBatch() {
            BindReceiptBatchGrid();

        }

        function rwAdhocReceipts_OnClientShow(sender, args) {           
            rgAdhocReceiptBatch_OnGridCreated($find("<%= rgAdhocReceiptBatch.ClientID %>"), '');           
                    
        }

        function rgAdhocReceiptBatch_OnRowSelected(sender, args) {            
            $find('<%= rwAdhocReceipts.ClientID %>').close();
            BatchReceiptsReturn(args.get_item()._dataItem.BatchDate,args.get_item()._dataItem.DESCRIPTION, args.get_item()._dataItem.adh_rec_bch_id);
        }

        function rwAdhocReceipts_OnClientClose(sender, args) {
            $find("<%= rdpRecpDate.ClientID %>").set_selectedDate(null);
            $find("<%= rtbRwDescription.ClientID %>").set_value("");
        }

         function KeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                if (sender.innerHTML != "") {
                    $find("<%=rbFindReceiptsBatch.ClientID %>").click();
                    sender.focus();
                }
                else {
                    EmptyAdhocReceiptBatchGrid();
                    sender.focus();
                }
            }
        }



    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow runat="server" ID="rwAdhocReceipts" Title="Select Receipt Batch" VisibleStatusbar="false"
    Width="490px" Height="390px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
    KeepInScreenBounds="true" OnClientShow="rwAdhocReceipts_OnClientShow" OnClientClose="rwAdhocReceipts_OnClientClose">
    <ContentTemplate>
        <table id="tblReceipts" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpRecpDate" runat="server">
                        <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="return KeyPress(this, event);" TabIndex="71">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblRwDescription" runat="server" Text="Description">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRwDescription" runat="server" MaxLength="60" Width="170px" onkeydown="return KeyPress(this, event);" TabIndex="72">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="padding-top:20px" colspan="4" align="center">
                    <telerik:RadButton ID="rbFindReceiptsBatch" runat="server" OnClientClicked="rbFindReceiptsBatch_OnClientClicked"
                        AutoPostBack="false" Text="Find" TabIndex="73">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgAdhocReceiptBatch" runat="server" CellSpacing="-1" GridLines="None" AutoGenerateColumns="false" AllowSorting="true"
                        GroupPanelPosition="Top"  AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="100">                      
                        <ClientSettings Selecting-AllowRowSelect="true" >
                            <ClientEvents OnRowSelected="rgAdhocReceiptBatch_OnRowSelected" OnCommand="rgAdhocReceiptBatch_OnCommand" OnGridCreated="rgAdhocReceiptBatch_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true"/>
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="adh_rec_bch_id">
                            <NoRecordsTemplate>
                                <center>
                                    No Receipt records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle HorizontalAlign="center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="adh_rec_bch_id" FilterControlAltText="Filter adh_rec_bch_id column"
                                    SortExpression="adh_rec_bch_id" UniqueName="adh_rec_bch_id" Display="false">
                                </telerik:GridBoundColumn>                               
                                <telerik:GridBoundColumn DataField="BatchDate" HeaderStyle-HorizontalAlign="Center" FilterControlAltText="Filter BatchDate column"
                                    HeaderText="Date" SortExpression="BatchDate" UniqueName="BatchDate">
                                    <HeaderStyle Width="100px" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DESCRIPTION" HeaderStyle-HorizontalAlign="Center" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <HeaderStyle Width="200px" Font-Bold="true" />
                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>                               
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:HiddenField ID="hfRecBatchId" runat="server" />
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>