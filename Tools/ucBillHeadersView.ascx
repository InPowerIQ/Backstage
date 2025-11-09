<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucBillHeadersView.ascx.vb"
    Inherits="Tools_ucBillHeadersView" %>
<telerik:RadAjaxLoadingPanel ID="ralpBillHdrsView" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbAltKeys" runat="server">
    <script language="javascript" type="text/javascript">       

        var restrictEnterKeyBillFlag = "N";

        function keyPressClickBills(sender, args) {
            if ((args.get_keyCode() == 13)) {
                setTimeout(function () {
                    if (restrictEnterKeyBillFlag == "N") {
                        document.getElementById("<%= rbFindQryBil.ClientID %>").click();
                    }
                }, 300);
            }
        }

        function ibSearchQryBills_OnClientClick(sender, args) {           
            $find("<%= rtbBilNum.ClientID %>").set_value("");
            $find("<%= rtbGrpNumQryBil.ClientID %>").set_value("");
            $find("<%= rdpBilDateQry.ClientID %>").set_selectedDate("");
            $find("<%= rdpGLDateQryBil.ClientID %>").set_selectedDate("");
            $find('<%= rwQryBillsList.ClientID %>').set_title("Approved Bills/ Memos");
            $find('<%= rwQryBillsList.ClientID %>').show();
            $find("<%= rwQryBillsList.ClientID %>").set_height(document.getElementById("<%= tblQryBillsList.ClientID %>").clientHeight + 75);
            BindEmptyQryBillsListGrid();
            $find("<%= rtbBilNum.ClientID %>").focus();
            return false;
        }

        function rgQryBills_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 250;
            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
        }

        function rgQryBills_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort") {
                BindQryBillsListGrid();
            }
        }

         function rgQryBillsList_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 250;
            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
        }

        function rgQryBillsList_OnCommand(sender, args) {              
            args.set_cancel(true);
            if (args.get_commandName() == "Sort") {
                BindQryBillsListGrid();
            }
        }

        function rgQryBillsList_OnRowSelected(sender, args) {
            document.getElementById("<%= hfQryBilHdrID.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("BilHdrId").innerHTML.trim();
            $find('<%= rwQryBillsList.ClientID %>').close();
            BillHdrsViewReturn(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("BilHdrId").innerHTML.trim());
        }

        function rbFindQryBil_OnClientClicked() {
            restrictEnterKeyBillFlag = "Y";
            BindQryBillsListGrid();
        }

        function BindQryBillsListGrid() {
            $find('<%= ralpBillHdrsView.ClientID %>').show('<%= rgQryBillsList.ClientID %>');
            var filterCond = "";
            var masterTableView = $find("<%= rgQryBillsList.ClientID %>").get_masterTableView();
            if ($find("<%= rtbBilNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " bhv.bil_hdr_id = '" + $find("<%= rtbBilNum.ClientID %>").get_value() + "'";
            }
            if ($find("<%= rtbGrpNumQryBil.ClientID %>").get_value() != "") {
                if (filterCond == "")
                    filterCond = " UPPER(bhv.grp_num) like '" + $find("<%= rtbGrpNumQryBil.ClientID %>").get_value().toString().toUpperCase() + "%'";
                else
                    filterCond = filterCond + " AND UPPER(bhv.grp_num) like '" + $find("<%= rtbGrpNumQryBil.ClientID %>").get_value().toString().toUpperCase() + "%'";
            }
            if ($find("<%= rdpBilDateQry.ClientID %>").get_selectedDate() != null) {
                if (filterCond == "")
                    filterCond = " bhv.bill_date = '" + $find("<%= rdpBilDateQry.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                else
                    filterCond = filterCond + " AND bhv.bill_date = '" + $find("<%= rdpBilDateQry.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            if ($find("<%= rdpGLDateQryBil.ClientID %>").get_selectedDate() != null) {
                if (filterCond == "")
                    filterCond = " bhv.gl_date = '" + $find("<%= rdpGLDateQryBil.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                else
                    filterCond = filterCond + " AND bhv.gl_date = '" + $find("<%= rdpGLDateQryBil.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            if (filterCond != "")
                wsAccount.GetQryBills(masterTableView.get_sortExpressions().toString(), filterCond, GetQryBillsSuccess, GetQryBillsFailure);
            else {
                $find('<%= ralpBillHdrsView.ClientID %>').hide('<%= rgQryBillsList.ClientID %>');
                BindEmptyQryBillsListGrid();
            }
             return false;
        }

        function GetQryBillsSuccess(QryBillsList) {
            var rgQryBillsList = $find('<%= rgQryBillsList.ClientID %>').get_masterTableView();
            if (QryBillsList.length > 0) {
                if (QryBillsList[0].ErrMsg == "SUCCESS") {
                    rgQryBillsList.set_dataSource(QryBillsList);
                    rgQryBillsList.dataBind();
                    $find('<%= rgQryBillsList.ClientID %>').clearSelectedItems();
                }
                else {
                    alert(QryBillsList[0].ErrMsg);
                }
            }
            else {
                BindEmptyQryBillsListGrid();
            }
            restrictEnterKeyBillFlag = "N";
            rgQryBillsList_OnGridCreated($find('<%= rgQryBillsList.ClientID %>'), '');
            $find('<%= ralpBillHdrsView.ClientID %>').hide('<%= rgQryBillsList.ClientID %>');
            $find("<%= rwQryBillsList.ClientID %>").set_height(document.getElementById("<%= tblQryBillsList.ClientID %>").clientHeight + 50);
            return false;
        }

        function GetQryBillsFailure(result) {
            $find('<%= ralpBillHdrsView.ClientID %>').hide('<%= rgQryBillsList.ClientID %>');
            restrictEnterKeyBillFlag = "N";
            alert(result.get_message());
        }

        function BindEmptyQryBillsListGrid() {
            var masterTableView = $find("<%= rgQryBillsList.ClientID %>").get_masterTableView();           
            masterTableView.set_virtualItemCount(0);
            masterTableView.set_dataSource(new Array());
            masterTableView.dataBind(); 
            rgQryBillsList_OnGridCreated($find('<%= rgQryBillsList.ClientID %>'), '');
            return false;
        }

        function Showalert() {
            alert(document.getElementById("<%= hfExceptionMess.ClientID %>").value);
        }

        function BindQryBillsGrid() {
            wsAccount.GetQryBillsList(document.getElementById("<%= hfQryBilHdrID.ClientID %>").value, GetQryBillsListSuccess, GetQryBillsListFailure);
            $find('<%= ralpBillHdrsView.ClientID %>').hide('<%= rgQryBills.ClientID %>');
        }

        function GetQryBillsListSuccess(QryBills) {
            var rgQryBills = $find('<%= rgQryBills.ClientID %>').get_masterTableView();
            if (QryBills.length > 0) {
                if (QryBills[0].ErrMsg == "SUCCESS") {
                    rgQryBills.set_dataSource(QryBills);
                    rgQryBills.dataBind();
                    $find('<%= rgQryBills.ClientID %>').clearSelectedItems();
                }
                else {
                    alert(QryBills[0].ErrMsg);
                }
            }
            else {
                BindEmptyBills();
            }
            rgQryBills_OnGridCreated($find('<%= rgQryBills.ClientID %>'), '');
            $find('<%= ralpBillHdrsView.ClientID %>').hide('<%= rgQryBills.ClientID %>');

        }

        function GetQryBillsListFailure(result) {
            alert(result.get_message());
        }

        function BindEmptyBills() {
            var masterTableView = $find("<%= rgQryBills.ClientID %>").get_masterTableView();
            masterTableView.clearSelectedItems();
            masterTableView.set_virtualItemCount(0);
            masterTableView.set_dataSource(new Array());
            masterTableView.dataBind();
            rgQryBills_OnGridCreated($find("<%= rgQryBills.ClientID %>"), "");
            return false;
        }

      
    </script>
</telerik:RadScriptBlock>
<div id="divBillHdrsView" runat="server">
    <table id="tblBillHdrsView" runat="server">
        <tr>
            <td colspan="2">
                <asp:Label ID="lblQryBills" runat="server" Text="Query Bills"></asp:Label>
                <asp:ImageButton ID="ibSearchQryBills" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                    ToolTip="Search Bills" ImageAlign="Bottom" Width="18px" Height="18px" OnClientClick="return ibSearchQryBills_OnClientClick(this);" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgQryBills" runat="server" Width="930px" AutoGenerateColumns="False"
                    AllowSorting="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                    <ClientSettings>
                        <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                        <ClientEvents OnGridCreated="rgQryBills_OnGridCreated" OnCommand="rgQryBills_OnCommand" />
                    </ClientSettings>
                    <MasterTableView ClientDataKeyNames="BIL_HDR_ID" TableLayout="Fixed">
                        <Columns>
                            <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                HeaderText="Bill Num" UniqueName="BIL_HDR_ID">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="BIL_TYP_CODE" FilterControlAltText="Filter BIL_TYP_CODE column"
                                HeaderText="Type" UniqueName="BIL_TYP_CODE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="BIL_AMT" FilterControlAltText="Filter BIL_AMT column"
                                HeaderText="Amount" UniqueName="BIL_AMT" DataFormatString="{0:N}">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="BILL_DATE" FilterControlAltText="Filter BILL_DATE column"
                                HeaderText="Bill Date" UniqueName="BILL_DATE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                HeaderText="Group Num" UniqueName="GRP_NUM">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                HeaderText="Location" UniqueName="REP_LOC_CODE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="GL_DATE" FilterControlAltText="Filter GL_DATE column"
                                HeaderText="GL Date" UniqueName="GL_DATE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="BIL_PERIOD_START_DATE" FilterControlAltText="Filter BIL_PERIOD_START_DATE column"
                                HeaderText="Start Date" UniqueName="BIL_PERIOD_START_DATE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="BIL_PERIOD_END_DATE" FilterControlAltText="Filter BIL_PERIOD_END_DATE column"
                                HeaderText="End Date" UniqueName="BIL_PERIOD_END_DATE">
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                            </telerik:GridBoundColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:HiddenField ID="hfQryBilHdrID" runat="server" Value="0" />
            </td>
            <td style="vertical-align: top;">
                <telerik:RadButton ID="rbReport" runat="server" Text="Report" Visible="false">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <telerik:RadWindow ID="rwQryBillsList" runat="server" Behaviors="Close,Move" EnableShadow="true"
        Modal="true" VisibleStatusbar="false" Opacity="100" Width="950px">
        <ContentTemplate>
            <table id="tblQryBillsList" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td style="width: 55px; padding-left: 20px;">
                        <asp:Label ID="lblBilNum" runat="server" Text="Bill Num"></asp:Label>
                    </td>
                    <td style="width: 115px;">
                        <telerik:RadTextBox ID="rtbBilNum" runat="server" Width="100px" TabIndex="1" MaxLength="10" ClientEvents-OnKeyPress="keyPressClickBills">
                        </telerik:RadTextBox>
                    </td>
                    <td style="width: 60px;">
                        <asp:Label ID="lblGrpNumQryBil" runat="server" Text="Grp Num"></asp:Label>
                    </td>
                    <td style="width: 100px;">
                        <telerik:RadTextBox ID="rtbGrpNumQryBil" runat="server" Width="100px" TabIndex="2" ClientEvents-OnKeyPress="keyPressClickBills"
                            MaxLength="10">
                        </telerik:RadTextBox>
                    </td>
                    <td style="width: 55px; padding-left: 20px;">
                        <asp:Label ID="lblBilDateQry" runat="server" Text="Bill Date"></asp:Label>
                    </td>
                    <td style="width: 110px;">
                        <telerik:RadDatePicker ID="rdpBilDateQry" runat="server" Width="100px">
                            <DateInput ID="diBilDateQry" TabIndex="4" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="keyPressClickBills">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td style="width: 52px;">
                        <asp:Label ID="lblGLDateQryBil" runat="server" Text="GL Date"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpGLDateQryBil" runat="server" Width="100px">
                            <DateInput ID="diGLDateQryBil" TabIndex="4" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="keyPressClickBills">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr align="center">
                    <td colspan="8">
                        <telerik:RadButton ID="rbFindQryBil" runat="server" Text="Find" AutoPostBack="false"
                            TabIndex="5" OnClientClicked="rbFindQryBil_OnClientClicked">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfExceptionMess" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td colspan="8">
                        <telerik:RadGrid ID="rgQryBillsList" runat="server" AutoGenerateColumns="false" Width="100%"
                            AllowSorting="true">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnCommand="rgQryBillsList_OnCommand" OnRowSelected="rgQryBillsList_OnRowSelected"
                                    OnGridCreated="rgQryBillsList_OnGridCreated" />
                            </ClientSettings>
                            <MasterTableView AllowMultiColumnSorting="true" Width="100%">
                                <NoRecordsTemplate>
                                    No records to display.
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn>
                                        <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="BilHdrId" FilterControlAltText="Filter BilHdrId column"
                                        HeaderText="Bill Num" UniqueName="BilHdrId" SortExpression="bil_hdr_id">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BilTypCode" FilterControlAltText="Filter BilTypCode column"
                                        HeaderText="Bill Type" UniqueName="BilTypCode" SortExpression="bil_typ_code">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                        HeaderText="Grp Num" UniqueName="GrpNum" SortExpression="grp_num">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BillAmt" FilterControlAltText="Filter BillAmt column"
                                        HeaderText="Amount" UniqueName="BillAmt" SortExpression="bil_amt" DataFormatString="{0:F2}">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="RepLocCode" FilterControlAltText="Filter RepLocCode column"
                                        HeaderText="Location" UniqueName="RepLocCode" SortExpression="rep_loc_code">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BillDate" FilterControlAltText="Filter BillDate column"
                                        HeaderText="Bill Date" UniqueName="BillDate" SortExpression="bill_date">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="GlDate" FilterControlAltText="Filter GlDate column"
                                        HeaderText="GL Date" UniqueName="GlDate" SortExpression="gl_date">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="StartDate" FilterControlAltText="Filter StartDate column"
                                        HeaderText="Start Date" UniqueName="StartDate" SortExpression="bil_period_start_date">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="EndDate" FilterControlAltText="Filter EndDate column"
                                        HeaderText="End Date" SortExpression="bil_period_end_date" UniqueName="EndDate">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
</div>
