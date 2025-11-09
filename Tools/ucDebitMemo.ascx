<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDebitMemo.ascx.vb"
    Inherits="Bill_ucDebitMemo" %>
<asp:HiddenField ID="hfCredMemo" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpDebitMemo" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbDebitMemo" runat="server">
    <script type="text/javascript">

        var cred = ""
        var txtGrpNum, txtCRBillNum, txtRepLocCode, txtDBBillNum, txtBillDate, txtStartDate, txtEndDate, txtGlDate, txtDescription;
        function ucDebitMemo(Credit) {              
            var rgDebitMemo = $find("<%= rgDebitMemo.ClientID %>");
            var filterRow = $telerik.$(rgDebitMemo.get_element()).find(".rgFilterRow");
            txtGrpNum = $telerik.findElement(filterRow[0], "grp_num");
            txtCRBillNum = $telerik.findElement(filterRow[0], "CR_bill_num");
            txtRepLocCode = $telerik.findElement(filterRow[0], "rep_loc_code");
            txtDBBillNum = $telerik.findElement(filterRow[0], "DB_bill_num");
            txtBillDate = $telerik.findElement(filterRow[0], "bill_date");
            txtStartDate = $telerik.findElement(filterRow[0], "bil_period_start_date");
            txtEndDate = $telerik.findElement(filterRow[0], "bil_period_end_date");
            txtGlDate = $telerik.findElement(filterRow[0], "gl_date");
            txtDescription = $telerik.findElement(filterRow[0], "BillDescription");            
            if (Credit == "N") {
                var table = $find("<%= rgDebitMemo.ClientID %>").get_masterTableView();
                var CR_bill_num = table.getColumnByUniqueName("CR_bill_num");
                table.hideColumn(CR_bill_num.get_element().cellIndex);
            }
            else if (Credit == "Y") {
                $find("<%= rwFindDebitMemo.ClientID %>").set_title("Credit Memo");
                var table = $find("<%= rgDebitMemo.ClientID %>").get_masterTableView();
                var DB_bill_num = table.getColumnByUniqueName("DB_bill_num");
                table.hideColumn(DB_bill_num.get_element().cellIndex);                
            }    
            cred = Credit;
            $find("<%= rwFindDebitMemo.ClientID %>").show();
            if ($find("<%= rcbStatusTypes.ClientID%>").get_value() == "") {
                $find("<%= rcbStatusTypes.ClientID%>").findItemByText("NEW").select();
            }            
            $telerik.findElement(filterRow[0], "grp_num").focus();
            if (txtGrpNum.value == "" && txtCRBillNum.value == "" && txtDBBillNum.value == "" && txtRepLocCode.value == "" && txtBillDate.value == "" && txtStartDate.value == "" && txtEndDate.value == "" && txtGlDate.value == "" && txtDescription.value == "") {
                MemoEmptyGrid();
                return false;
            }
            else {
                BindMemoGrid();
                }           
        }

        function rbFind_OnClientClicking(sender, args) {                
            if (txtGrpNum.value == "" && txtCRBillNum.value == "" && txtDBBillNum.value == "" && txtRepLocCode.value == "" && txtBillDate.value == "" && txtStartDate.value == "" && txtEndDate.value == "" && txtGlDate.value == "" && txtDescription.value == "") {
                alert("Please give any one filter criteria");
                MemoEmptyGrid();
                return false;
            }
            else {
                BindMemoGrid();
            }
        }

        function rbClear_OnClientClicking(sender, args) {               
            args.set_cancel(true);
            $find("<%=rgDebitMemo.ClientID %>").get_masterTableView().get_filterExpressions().clear();
            txtGrpNum.value = "";
            txtCRBillNum.value = "";
            txtRepLocCode.value = "";
            txtDBBillNum.value = "";
            txtBillDate.value = "";
            txtStartDate.value = "";
            txtEndDate.value = "";
            txtGlDate.value = "";
            txtDescription.value = "";
            MemoEmptyGrid();
        }

        function gridKeyDown(evt) {
            if (evt.keyCode == 119) {
                evt.preventDefault();
                document.activeElement.blur();
                setTimeout(function () { rbFind_OnClientClicking("rbFind", ''); }, 100);
            }
        }

        function BindMemoGrid() {             
            var filterCond = "";
            var masterTableView = $find("<%= rgDebitMemo.ClientID%>").get_masterTableView();
            masterTableView.clearSelectedItems();
            var filterExpressions = masterTableView.get_filterExpressions();                  
            if ($find("<%= rcbStatusTypes.ClientID%>").get_value() != "") {
                filterCond = "AND bh.bil_sta_id = " + $find("<%=rcbStatusTypes.ClientID %>").get_value();
            }

            pageIndex = masterTableView.get_currentPageIndex();
            $find("<%= ralpDebitMemo.ClientID %>").show("<%= rgDebitMemo.ClientID%>");
            wsBill.GetMemoDetails(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), cred, filterExpressions.toList(), filterCond, GetMemoDetailsSuccess, GetMemoDetailsFailure);
            return false;
        }
        var pageIndex = "";
        function GetMemoDetailsSuccess(MemoDetails) {
            var rgDebitMemo = $find("<%= rgDebitMemo.ClientID %>").get_masterTableView();
            if (MemoDetails.length > 0) {
                if (MemoDetails[0].ErrMsg == "SUCCESS") {
                    rgDebitMemo.set_virtualItemCount(MemoDetails[0].RowCount);
                    rgDebitMemo.set_dataSource(MemoDetails);
                    rgDebitMemo.dataBind()
                    rgDebitMemo_GridCreated($find("<%= rgDebitMemo.ClientID %>"), '');
                }
                else {
                    alert(MemoDetails[0].ErrMsg);
                }
            }
            else {
                MemoEmptyGrid();
            }
            rgDebitMemo_GridCreated($find("<%= rgDebitMemo.ClientID %>"), '');
            $find("<%= rwFindDebitMemo.ClientID %>").set_height(document.getElementById("<%= tblDebitMemo.ClientID %>").clientHeight + 50);
            $find("<%= ralpDebitMemo.ClientID %>").hide("<%= rgDebitMemo.ClientID %>");
            return false;

        }

        function GetMemoDetailsFailure(result) {
            $find("<%= ralpDebitMemo.ClientID %>").hide("<%= rgDebitMemo.ClientID %>");
            alert(result.get_message());
        }

        function rgDebitMemo_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (scrollArea != null) {
                if (200 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = 200 + "px";
                }
            }
        }

        function rgDebitMemo_OnCommand(sender, args) {
            if (args.get_commandName() == "Filter") {
                args.set_cancel(true);
            }            
            if (args.get_commandName() == "Page") {
                args.set_cancel(true);
                BindMemoGrid();
            }
        }

        function rgDebitMemo_OnRowSelected(sender, args) {                    
            ucDebitMemoSelectReturn(args.get_item().get_dataItem()["billhdrid"], args.get_item().get_dataItem()["Status_id"], args.get_item().get_dataItem()["StatusCode"], args.get_item().get_dataItem()["bil_typ_id"], args.get_item().get_dataItem()["cr_for_bil_hdr_id"], args.get_item().get_dataItem()["rep_loc_id"], $find("<%= rgDebitMemo.ClientID %>").get_masterTableView().get_filterExpressions(), $find("<%= rcbStatusTypes.ClientID %>").get_value());
            $find("<%= rwFindDebitMemo.ClientID %>").close();
        }

        function rwFindDebitMemo_OnClientClose(sender, args) {             
            $find("<%= rgDebitMemo.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgDebitMemo.ClientID %>").get_masterTableView().dataBind();
        }

        function MemoEmptyGrid() {
            var rgDebitMemo = $find("<%= rgDebitMemo.ClientID %>").get_masterTableView();
            rgDebitMemo.clearSelectedItems();
            rgDebitMemo.set_dataSource(new Array());
            rgDebitMemo.set_virtualItemCount(0);
            rgDebitMemo.dataBind();
            rgDebitMemo_GridCreated($find("<%= rgDebitMemo.ClientID %>"), '');
            $find("<%= rwFindDebitMemo.ClientID %>").set_height(document.getElementById("<%= tblDebitMemo.ClientID %>").clientHeight + 50);
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwFindDebitMemo" Title="Debit Memo" runat="server" OnClientClose="rwFindDebitMemo_OnClientClose"
    Behaviors="Close, Move" Modal="true" VisibleStatusbar="false" DestroyOnClose="true"
    Width="950px" Height="220px" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblDebitMemo" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td width="50px">
                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                </td>
                <td width="110px">
                    <telerik:RadComboBox ID="rcbStatusTypes" runat="server" DataSourceID="sdsStatusTypes"
                        AutoPostBack="false" Width="100px" DataValueField="bil_sta_id" DataTextField="bill_status_code"
                        MarkFirstMatch="true" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                        ChangeTextOnKeyBoardNavigation="true">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="All" Value="" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
                <td>
                    <telerik:RadButton ID="rbFind" runat="server" Text="Find (F8)" OnClientClicking="rbFind_OnClientClicking"
                        UseSubmitBehavior="false" AutoPostBack="false">
                    </telerik:RadButton>           
                    <telerik:RadButton ID="rbClear" runat="server" Text="Clear" OnClientClicking="rbClear_OnClientClicking"
                        UseSubmitBehavior="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="5">
                    <telerik:RadGrid ID="rgDebitMemo" runat="server" AllowPaging="true" GroupPanelPosition="Top"
                        AllowFilteringByColumn="true" PagerStyle-AlwaysVisible="true" PageSize="10" ResolvedRenderMode="Classic"
                        PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10" AllowMultiRowSelection="false"
                        Width="100%" OnkeyDown="gridKeyDown(event);">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnGridCreated="rgDebitMemo_GridCreated" Scrolling-AllowScroll="true"
                            Scrolling-ScrollHeight="100px" Selecting-AllowRowSelect="true" Scrolling-UseStaticHeaders="true"
                            ClientEvents-OnRowSelected="rgDebitMemo_OnRowSelected" ClientEvents-OnCommand="rgDebitMemo_OnCommand">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" Width="100%" CurrentResetPageIndexAction="SetPageIndexToFirst"
                            PageSize="10" AllowPaging="true" AutoGenerateColumns="false" CommandItemDisplay="None">
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" UniqueName="grp_num"
                                    FilterControlAltText="Filter grp_num column" SortExpression="grp_num" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="120px" ItemStyle-HorizontalAlign="Left" ItemStyle-Width="120px"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="bill_num" FilterControlAltText="Filter bill_num column"
                                    HeaderText="CR Memo Num" SortExpression="bill_num" UniqueName="CR_bill_num" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    <ClientItemTemplate>
                                                    <div Style="text-align: right ;" >
                                                           #= bill_num #        
                                                    </div>           
                                    </ClientItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="rep_loc_code" HeaderText="Location" UniqueName="rep_loc_code"
                                    FilterControlWidth="60%" SortExpression="rep_loc_code" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" FilterControlAltText="Filter rep_loc_code column"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="120px"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-Width="120px"
                                    ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="bill_num" FilterControlAltText="Filter bill_num column"
                                    FilterControlWidth="60%" HeaderText="DB Memo Num" SortExpression="bill_num" UniqueName="DB_bill_num"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                    <ClientItemTemplate>
                                                    <div Style="text-align: right ;" >
                                                           #= bill_num #        
                                                    </div>           
                                    </ClientItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="bill_date" HeaderText="Stmt Date" DataFormatString="{0:dd-MMM-yy}"
                                    FilterControlWidth="75%" HeaderStyle-Width="90px" DataType="System.DateTime"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                    SortExpression="bill_date" FilterDateFormat="MM-dd-yyyy" UniqueName="bill_date"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="90px" 
                                    ItemStyle-CssClass="HorizontalAlign" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                    <ItemStyle HorizontalAlign ="Center" />                                    
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="bil_period_start_date" HeaderText="Start Date"
                                    DataFormatString="{0:dd-MMM-yy}" FilterControlWidth="75%" HeaderStyle-Width="90px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    PickerType="None" SortExpression="bil_period_start_date" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="bil_period_start_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="90px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="bil_period_end_date" HeaderText="End Date"
                                    DataFormatString="{0:dd-MMM-yy}" FilterControlWidth="75%" HeaderStyle-Width="90px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    PickerType="None" SortExpression="bil_period_end_date" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="bil_period_end_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="90px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="gl_date" HeaderText="GL Date" DataFormatString="{0:dd-MMM-yy}"
                                    FilterControlWidth="75%" HeaderStyle-Width="90px" DataType="System.DateTime"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                    SortExpression="gl_date" FilterDateFormat="MM-dd-yyyy" UniqueName="gl_date" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="90px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="BillDescription" HeaderText="Description" UniqueName="BillDescription"
                                    SortExpression="BillDescription" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="280px" FilterControlAltText="Filter BillDescription column" ItemStyle-Width="280px"
                                    ItemStyle-HorizontalAlign="Left" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="billhdrid" Visible="false" DataField="billhdrid">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="grp_id" Visible="false" DataField="grp_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="bil_dtl_id" Visible="false" DataField="bil_dtl_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="prt_cvg_id" Visible="false" DataField="prt_cvg_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="rep_loc_id" Visible="false" DataField="rep_loc_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="Status_id" Visible="false" DataField="Status_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="StatusCode" Visible="false" DataField="StatusCode">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="bil_typ_id" Visible="false" DataField="bil_typ_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="cr_for_bil_hdr_id" Visible="false" DataField="cr_for_bil_hdr_id">
                                </telerik:GridBoundColumn>
                                <%-- <telerik:GridBoundColumn UniqueName="rep_loc_id" Visible="false" DataField="rep_loc_id">
                                </telerik:GridBoundColumn>--%>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsStatusTypes" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand=" SELECT 
                            bil_sta_id
                            , bill_status_code
                         FROM
                             bill_status_types"></asp:SqlDataSource>
    </ContentTemplate>
</telerik:RadWindow>
