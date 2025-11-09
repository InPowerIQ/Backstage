<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchReceiptBatch.ascx.vb"
    Inherits="Tools_ucSearchReceiptBatch" %>
<asp:HiddenField ID="hfMode" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpSelReceipts" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow runat="server" ID="rwReceipts" Title="Select Receipt Batch" VisibleStatusbar="false"
    Width="490px" Height="390px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
    KeepInScreenBounds="true" OnClientShow="rwReceipts_OnClientShow">
    <ContentTemplate>
        <table id="tblReceipts" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpRecpDate" runat="server">
                        <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="return TextBoxKeyPress(this, event);" TabIndex="71">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblRwDescription" runat="server" Text="Description">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRwDescription" runat="server" Width="170px" onkeydown="return TextBoxKeyPress(this, event);" TabIndex="72">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbFind" runat="server" OnClientClicked="rbFind_OnClientClicked"
                        AutoPostBack="false" Text="Find" TabIndex="73">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgReceiptBatch" runat="server" CellSpacing="-1" GridLines="None" AutoGenerateColumns="false" AllowSorting="false"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowPaging="true">
                        <PagerStyle Mode="NumericPages" AlwaysVisible="true" PageButtonCount="5">
                        </PagerStyle>
                        <ClientSettings Selecting-AllowRowSelect="true" >
                            <ClientEvents OnRowSelected="selReceBatch" OnCommand="rgReceiptBatch_OnCommand" OnGridCreated="rgReceiptBatch_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true"/>
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BatchID">
                            <NoRecordsTemplate>
                                <center>
                                    No Receipt records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle HorizontalAlign="center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="BatchID" FilterControlAltText="Filter BatchID column"
                                    SortExpression="BatchID" UniqueName="BatchID" Display="false">
                                </telerik:GridBoundColumn>
                                <%--<telerik:GridTemplateColumn DataField="BatchDate" FilterControlAltText="Filter BatchDate column"
                                    HeaderText="Date" SortExpression="BatchDate" UniqueName="BatchDate">
                                    <ItemTemplate>
                                        <asp:Label ID="lblRecBchDate" runat="server" SkinID="NoBold" Text='<%# Eval("BatchDate", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                </telerik:GridTemplateColumn>--%>
                                <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter BatchDate column"
                                    HeaderText="Date" SortExpression="BatchDate" UniqueName="BatchDate">
                                    <HeaderStyle Width="100px" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <HeaderStyle Width="200px" Font-Bold="true" />
                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS">
                                    <HeaderStyle Width="80px" Font-Bold="true" />
                                    <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:Button ID="btnReceiptBatch" runat="server" Style="display: none;" />
<div id="divScript" runat="server">
    <telerik:RadScriptBlock ID="rsbSelectReceipts" runat="server">
        <script type="text/javascript">

            function rbFind_OnClientClicked(sender, args) {                 
                BindReceiptsGrid();
            }


            function rgReceiptBatch_OnCommand(sender, args) {                
                // Modified By Vignesh Babu.S.S on 12-07-2016
                if (args.get_commandName() == "Page" && $find("<%= rdpRecpDate.ClientID %>").get_selectedDate() == null && $find("<%= rtbRwDescription.ClientID %>").get_value() == "")
                    ucSearchReceipts();
                else
                    BindReceiptsGrid();
                args.set_cancel(true);
            }

            function TextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {

                    if (sender.innerHTML != "") {
                        $find("<%=rbFind.ClientID %>").click();
                        sender.focus();
                    }
                    else {
                        EmptyReceiptsGrid();
                        sender.focus();
                    }

                }
            }

            function ucSearchReceipts() {                
                var masterTableView = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();
                var mode = document.getElementById("<%= hfMode.clientID %>").value;
                var filterCond = "";
                var rdpdate = $find("<%= rdpRecpDate.ClientID %>");
                var rtbDesc = $find("<%=rtbRwDescription.ClientID %>");
                rdpdate.clear();
                rtbDesc.clear();
                // Modified By Vignesh Babu.S.S on 12-07-2016
                $find("<%= ralpSelReceipts.ClientID %>").show("<%= rgReceiptBatch.ClientID %>");
                wsPMSystem.GetReceipts(masterTableView.get_sortExpressions().toString(), filterCond, mode, "No", masterTableView.get_currentPageIndex(), GetReceiptListSuccess, GetReceiptListFailure);
            }

            function selReceBatch(sender, args) {
                ucSearchReceiptsReturn(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndex()], "BatchID").innerHTML, sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndex()], "BatchDate").innerHTML, sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndex()], "DESCRIPTION").innerHTML);
                $find("<%=rwReceipts.ClientID %>").close();

            }

            function BindReceiptsGrid() {
                $find("<%= ralpSelReceipts.ClientID %>").show("<%= rgReceiptBatch.ClientID %>");
                var mode = document.getElementById("<%= hfMode.clientID %>").value;

                var filterCond = "";
                var masterTableView = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();

                if ($find("<%= rdpRecpDate.ClientID %>").get_selectedDate() != null) {

                    if (document.getElementById("<%= hfMode.clientID %>").value == "Invoice") {
                        filterCond = filterCond + " AND batch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                    }
                    else if (document.getElementById("<%= hfMode.clientID %>").value == "Claim") {
                        filterCond = filterCond + " AND  pm_rec_bch_date  = '" + $find("<%= rdpRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";

                    }

                }

                if ($find("<%= rtbRwDescription.ClientID %>").get_value() != "") {
                    if (document.getElementById("<%= hfMode.clientID %>").value == "Invoice") {
                        filterCond = filterCond + " AND upper(Description) like '" + $find("<%= rtbRwDescription.ClientID %>").get_value() + "%'";
                    }
                    else if (document.getElementById("<%= hfMode.clientID %>").value == "Claim") {

                        filterCond = filterCond + " AND Description like '" + $find("<%= rtbRwDescription.ClientID %>").get_value() + "%'";
                    }

                }

                masterTableView.clearSelectedItems();
                if (filterCond != "") {
                    // Modified By Vignesh Babu.S.S on 12-07-2016
                    wsPMSystem.GetReceipts(masterTableView.get_sortExpressions().toString(), filterCond, mode, "Yes", masterTableView.get_currentPageIndex(), GetReceiptListSuccess, GetReceiptListFailure);

                }

                else {
                    EmptyReceiptsGrid();
                    $find("<%= ralpSelReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                }
                return false;
            }
            function GetReceiptListSuccess(RecpList) {
                var rgReceiptBatch = $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView();
                rgReceiptBatch.clearSelectedItems();
                if (RecpList.length > 0) {
                    if (RecpList[0].ErrMsg == "SUCCESS") {
                        // Added By Vignesh Babu.S.S on 12-07-2016
                        rgReceiptBatch.set_virtualItemCount(RecpList[0].RowCount);
                        rgReceiptBatch.set_dataSource(RecpList)
                        rgReceiptBatch.dataBind();
                    }
                    else {
                        alert(RecpList[0].ErrMsg);
                    }
                }
                else {
                    EmptyReceiptsGrid();
                }                
                rgReceiptBatch_OnGridCreated($find("<%= rgReceiptBatch.ClientID %>"), '');
                $find("<%=rwReceipts.ClientID %>").show();
                $find("<%= rwReceipts.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50);
                $find("<%= ralpSelReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>")
                $find("<%= rdpRecpDate.ClientID %>").get_dateInput().focus();
            }

            function GetReceiptListFailure(result) {
                $find("<%= ralpSelReceipts.ClientID %>").hide("<%= rgReceiptBatch.ClientID %>");
                alert(result.get_message());
            }

            function rwReceipts_OnClientShow(sender, args) {
                rgReceiptBatch_OnGridCreated($find("<%= rgReceiptBatch.ClientID %>"), '');
                hideAjax();
            }

            function rgReceiptBatch_OnGridCreated(sender, args) {
                var decidedHt = 250;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }

            }

            function EmptyReceiptsGrid() {
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgReceiptBatch.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwReceipts.ClientID %>").set_height(170);
                $find("<%= rgReceiptBatch.ClientID %>").GridDataDiv.style.height = "30px"
            }

            //            function rgReceiptBatch_OnRowDataBound(sender, args) {
            //                $telerik.findElement(args.get_item().get_element(), "lblRecBchDate").innerHTML = args.get_dataItem()["BatchDate"];
            //            }

        </script>
    </telerik:RadScriptBlock>
</div>
