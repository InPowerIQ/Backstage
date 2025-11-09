<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAdhocReceipts.ascx.vb" Inherits="Tools_ucAdhocReceipts" %>
<telerik:RadAjaxLoadingPanel ID="ralpAdhocInvoice" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbAdhocInvoice" runat="server">
    <script type="text/javascript">

        var showallflag = "N";
        function rgAdhocInvoice_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 250;
            if (decideHeight > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                $find("<%= rgAdhocInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgAdhocInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decideHeight + "px";
                $find("<%= rgAdhocInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgAdhocInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }

        function rgAdhocInvoice_OnCommand(sender, args) {
            args.set_cancel(true);           
            if (args.get_commandName() == "Page" || args.get_commandName() == "Sort") {               
                BindInvoicesGrid(showallflag);
                return false;
            }
            showallflag = "N";
            BindInvoicesGrid(showallflag);
        }

        function ucSearchAdhocInvoice() {
            $find("<%=rwAdhocInvoice.ClientID %>").show();
            showallflag = "N";
            BindInvoicesGrid(showallflag);
        }

        function BindInvoicesGrid(showallflag) {            
            var masterTableView = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            var filterCond = "";


            if ($find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND batch_date  = '" + $find("<%= rdpInvRecpDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
            }
            if ($find("<%= rtbDocumentNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND upper(document_num) like '" + $find("<%= rtbDocumentNum.ClientID %>").get_value() + "%'";
            }
            $find("<%= ralpAdhocInvoice.ClientID %>").show("<%= tblReceipts.ClientID %>");
            wsAdhocInvoice.GetAdhocInvoices(document.getElementById("<%= hfAdhGrpId.ClientID%>").value, showallflag, masterTableView.get_sortExpressions().toString(), filterCond, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), GetInvoicesListSuccess, GetInvoicesListFailure);

        }


        function rgAdhocSearchReceipts_OnRowSelected(sender, args) {
            $find("<%= rwAdhocInvoice.ClientID %>").close();
            ucAdhocSearchGroupResult(args.get_item()._dataItem.grp_id,args.get_item()._dataItem.adh_rec_id, args.get_item()._dataItem.document_num, args.get_item()._dataItem.batch_date, args.get_item()._dataItem.payment_type, args.get_item()._dataItem.amount,
                args.get_item()._dataItem.open_amount, args.get_item()._dataItem.applied_amount);
        }


        function GetInvoicesListSuccess(RecpList) {
            var rgAdhocInvoice = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            rgAdhocInvoice.clearSelectedItems();
            if (RecpList.length > 0) {
                if (RecpList[0].ErrMsg == "SUCCESS") {
                    rgAdhocInvoice.set_dataSource(RecpList);
                    rgAdhocInvoice.set_virtualItemCount(RecpList[0].RowCount);
                    rgAdhocInvoice.clearSelectedItems();
                    rgAdhocInvoice.dataBind();
                }
                else {
                    alert(RecpList[0].ErrMsg);
                }
            }
            else {
                EmptyAdhocInvoicesGrid();
            }
            rgAdhocInvoice_OnGridCreated($find("<%= rgAdhocInvoice.ClientID %>"), '');
              $find("<%= ralpAdhocInvoice.ClientID %>").hide("<%= tblReceipts.ClientID %>");
            $find("<%= rwAdhocInvoice.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50 + "px");
            $find("<%= rwAdhocInvoice.ClientID %>").set_width(document.getElementById("<%= rgAdhocInvoice.ClientID %>").clientWidth + 30 + "px");
              
        }

        function GetInvoicesListFailure(result) {
            alert(result.get_message());
        }


        function EmptyAdhocInvoicesGrid() {          
            var rgAdhocInvoice = $find("<%= rgAdhocInvoice.ClientID %>").get_masterTableView();
            rgAdhocInvoice.clearSelectedItems();
            rgAdhocInvoice.set_virtualItemCount(0);
            rgAdhocInvoice.set_dataSource(new Array());
            rgAdhocInvoice.dataBind();

            $find("<%= rgAdhocInvoice.ClientID %>").get_element().style.height = "100" + "px";

            $find("<%= rgAdhocInvoice.ClientID %>").repaint();

            $find("<%= rwAdhocInvoice.ClientID %>").set_height(document.getElementById("<%= tblReceipts.ClientID %>").clientHeight + 50 + "px");
            
          
        }

        function rwAdhocInvoice_OnClientShow(sender, args) {
            rgAdhocInvoice_OnGridCreated($find("<%= rgAdhocInvoice.ClientID %>"), '');
        }

        function rwAdhocInvoice_OnClientClose(sender, args) {            
            $telerik.findElement(document, "chkShowAll").checked = false;
            $find("<%= rdpInvRecpDate.ClientID %>").set_selectedDate(null);
            $find("<%= rtbDocumentNum.ClientID %>").set_value("");
        }       

        function chkShowAll_OnClick(sender, args) {
            if (sender.checked) {
                showallflag = "Y";
            }
            else {
                showallflag = "N";
            }
            BindInvoicesGrid(showallflag);
        }

        
        function rbInvFind_OnClientClicked(sender, args) {
            BindInvoicesGrid(showallflag);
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


    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow runat="server" ID="rwAdhocInvoice" Title="Select Invoice Receipts"  Width="1000px"
    VisibleStatusbar="false" Modal="true" ReloadOnShow="true" ViewStateMode="Enabled" 
    Top="20" Behaviors="Move,Close" OnClientShow="rwAdhocInvoice_OnClientShow" OnClientClose="rwAdhocInvoice_OnClientClose">
    <ContentTemplate>
        <table id="tblReceipts" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblRecpDate" runat="server" Text="Date">
                                </asp:Label>
                            </td>
                            <td style="width:1px"></td>
                            <td>
                                <telerik:RadDatePicker ID="rdpInvRecpDate" runat="server" Width="150px">
                                    <DateInput ID="diRecpDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="return TextBoxKeyPress(this, event);">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td style="width:15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblRwDocumentNum" runat="server" Text="Document Number">
                                </asp:Label>
                            </td>
                            <td style="width:5px"></td>
                            <td>
                                <telerik:RadTextBox ID="rtbDocumentNum" runat="server" Width="200px" MaxLength="20" onkeydown="return TextBoxKeyPress(this, event);"
                                    Wrap="false">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width:15px"></td>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbInvFind" runat="server" OnClientClicked="rbInvFind_OnClientClicked"
                                    AutoPostBack="false" Text="Find" Wrap="false">
                                </telerik:RadButton>
                            </td>
                            <td style="width:15px"></td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblShowAll" runat="server" Text="Show All">
                                </asp:Label>
                            </td>
                            <td>
                                <asp:CheckBox ID="chkShowAll" TabIndex="55" runat="server"
                                    OnClick="return chkShowAll_OnClick(this)" Checked="false" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgAdhocInvoice" runat="server" GridLines="None" GroupPanelPosition="Top" CellSpacing="-1" PageSize="100"
                                     AllowPaging="true" AllowSorting="true" PagerStyle-AlwaysVisible="true">                                    
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnRowSelected="rgAdhocSearchReceipts_OnRowSelected" OnCommand="rgAdhocInvoice_OnCommand" OnGridCreated="rgAdhocInvoice_OnGridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <center>
                                    No Receipt records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn>
                                                <HeaderStyle HorizontalAlign="center" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                                            </telerik:GridClientSelectColumn>
                                             <telerik:GridBoundColumn DataField="grp_id" 
                                                HeaderText="Group #" UniqueName="grp_id" Display="false"> 
                                                  <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center"  />
                                                <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num  column"
                                                SortExpression="document_num" HeaderText="Document#" UniqueName="document_num">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter Date column"
                                                HeaderText="Date" SortExpression="batch_date" UniqueName="batch_date">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type  column"
                                                HeaderText="Document Type" SortExpression="payment_type" UniqueName="payment_type">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount   column"
                                                HeaderText="Received Amount" SortExpression="amount" UniqueName="amount">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="open_amount" FilterControlAltText="Filter open_amount  column"
                                                HeaderText="Open Amount" SortExpression="open_amount" UniqueName="open_amount">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="applied_amount" FilterControlAltText="Filter applied_amount  column"
                                                HeaderText="Applied Amount" SortExpression="applied_amount" UniqueName="applied_amount">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:HiddenField ID="hfAdhGrpId" runat="server" />





