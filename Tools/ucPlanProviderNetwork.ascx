<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanProviderNetwork.ascx.vb"
    Inherits="Tools_ucPlanProviderNetwork" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelGrpNum" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwFindGrpnum" runat="server" Width="940px" Height="200px"
    Behaviors="Close,Resize,Move"   VisibleStatusbar="false" Title="Plan Provider Network " OnClientShow="rwFindGrpnum_OnClientShow">
    <ContentTemplate>
        <table id="tblPlanProviderNetwork" runat="server" width="100%">
            <tr>
                <td colspan="4">
                    <table>
                        <tr>
                            <td style=" width:100px;">
                                <asp:Label ID="lblGrpnum" runat="server" Text="Grp Num"></asp:Label>
                            </td>
                            <td style=" width:120px; " align="left">
                                <telerik:RadTextBox ID="rtbGrpNum" runat="server" TabIndex="50" onkeydown="return OnKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td width="100px"></td>
                            <td style=" width:100px;">
                                <asp:Label ID="lblPlanTye" runat="server" Text="Plan Type"></asp:Label>
                            </td>
                            <td style=" width:100px;">
                                <telerik:RadTextBox ID="rtbPlanTye" runat="server"  TabIndex="51"  Style="text-transform: uppercase"
                                   onkeydown="return OnKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <table>
                        <tr>
                            <td style=" width:100px;">
                                <asp:Label ID="lblEffectivedate" runat="server" Text="Effective Date"></asp:Label>
                            </td>
                            <td style=" width:100px;">
                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" TabIndex="52">
                                    <DateInput ID="DateInput1" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        runat="server" onkeydown="return OnKeyPress(this, event);" Width="80%">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                             <td width="100px"></td>
                            <td style=" width:100px;">
                                <asp:Label ID="lblTerminationDate" runat="server" Text="Termination Date"></asp:Label>
                            </td>
                            <td style=" width:100px;">
                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" TabIndex="53">
                                    <DateInput ID="DateInput2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        runat="server" onkeydown="return OnKeyPress(this, event);" Width="80%">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbtnSearch1" runat="server" AutoPostBack="false" OnClientClicked="rbtnSearch1_OnClientClicked"
                        TabIndex="54" Text="Search">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text="" Visible="false"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgPlanProviderNetwork" runat="server" AllowSorting="true" AllowPaging="false"
                        Font-Size="8pt" Width="100%">
                        <ClientSettings Scrolling-AllowScroll="true" ClientEvents-OnRowSelected="selPlanProviderPlan"
                            Selecting-AllowRowSelect="true" ClientEvents-OnGridCreated="rgPlanProviderNetwork_OnGridCreated"
                            ClientEvents-OnCommand="rgPlanProviderNetwork_OnCommand">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No Plan Provider Network records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Grp Num" DataField="grp_num" SortExpression="Grp_num"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Plan Type" DataField="pln_typ_code" SortExpression="pln_typ_code"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Eff Date" DataField="effective_date" SortExpression="effective_date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Term Date" DataField="termination_date" SortExpression="termination_date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Funding Type" DataField="pln_fnd_typ_code" SortExpression="Plan_find_type_code"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Network" DataField="pty_num" SortExpression="Network"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="grpname" SortExpression="Name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Network Name" DataField="ptyname" SortExpression="Networkname"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="180px" ItemStyle-Width="180px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock runat="server" ID="rsbPlanProviderNetwork">
    <script type="text/javascript">

        var pageIndex = "";
        function ucPlanProviderNetwork() {
            $find("<%= rtbGrpNum.ClientID %>").set_value("");
            $find("<%= rtbPlanTye.ClientID %>").set_value("");
            $find("<%= rdpEffectiveDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpTerminationDate.ClientID %>").set_selectedDate("");
            $find("<%= rwFindGrpnum.ClientID %>").show();
            EmptyProviderPlanGrid();
        }

        function EmptyProviderPlanGrid() {
            $find("<%= rgPlanProviderNetwork.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgPlanProviderNetwork.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPlanProviderNetwork.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwFindGrpnum.ClientID %>").set_height(200);
            $find("<%= rgPlanProviderNetwork.ClientID %>").GridDataDiv.style.height = "60px"
            $find("<%= rtbGrpNum.ClientID %>").focus();

        }

        function rgPlanProviderNetwork_OnCommand(sender, args) {
            BindPlanProviderGrid();
            args.set_cancel(true);
        }


        function BindPlanProviderGrid() {
            $find("<%= ralpSelGrpNum.ClientID %>").show("<%= rgPlanProviderNetwork.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgPlanProviderNetwork.ClientID %>").get_masterTableView();
            if ($find("<%= rtbPlanTye.ClientID %>").get_value() != "") {

                filterCond = filterCond + " AND pln_typ_code like '" + $find("<%= rtbPlanTye.ClientID %>").get_value() + "%'";

            }

            if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND grp_num like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND effective_date = '" + $find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }
            if ($find("<%= rdpTerminationDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND termination_date = '" + $find("<%= rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }
            pageIndex = masterTableView.get_currentPageIndex();
            masterTableView.clearSelectedItems();
            wsClaims.GetPlanProviderNetwork(masterTableView.get_sortExpressions().toString(), filterCond, GetPlanProviderNetworkFindListSuccess, GetPlanProviderNetworkFindListFailure);
        }

        function GetPlanProviderNetworkFindListSuccess(PlanProviderNetworkFindList) {
            var rgPlanProviderNetwork = $find("<%=  rgPlanProviderNetwork.ClientID %>").get_masterTableView();
            if (PlanProviderNetworkFindList.length > 0) {
                if (PlanProviderNetworkFindList[0].ErrMsg == "SUCCESS") {
                    rgPlanProviderNetwork.set_virtualItemCount(PlanProviderNetworkFindList[0].RowCount);
                    rgPlanProviderNetwork.set_dataSource(PlanProviderNetworkFindList);
                    rgPlanProviderNetwork.dataBind();
                }
                else {
                    alert(PlanProviderNetworkFindList[0].ErrMsg);
                }
            }
            else {
                EmptyProviderPlanGrid();
            }
            rgPlanProviderNetwork_OnGridCreated($find("<%= rgPlanProviderNetwork.ClientID %>"), '');
            $find("<%= rwFindGrpnum.ClientID %>").set_height(document.getElementById("<%= tblPlanProviderNetwork.ClientID %>").clientHeight + 40);
            $find("<%= rtbGrpNum.ClientID %>").focus();
            $find("<%= ralpSelGrpNum.ClientID %>").hide("<%= rgPlanProviderNetwork.ClientID %>");
            return false;
        }

        function GetPlanProviderNetworkFindListFailure(result) {
            $find("<%= ralpSelGrpNum.ClientID %>").hide("<%= rgPlanProviderNetwork.ClientID %>");
            alert("Problem in getting party list. Please contact administrator.");
        }

        function rbtnSearch1_OnClientClicked(sender, event) {
            BindPlanProviderGrid();
        }

        function selPlanProviderPlan(sender, args) {
            $find("<%= rwFindGrpnum.ClientID %>").close();
            ucPlanProviderNetworkReturn(args.get_item().get_dataItem()["grp_id"], args.get_item().get_dataItem()["grp_num"], args.get_item().get_dataItem()["pln_fnd_typ_code"], args.get_item().get_dataItem()["pty_num"], args.get_item().get_dataItem()["grpname"], args.get_item().get_dataItem()["pty_id"], args.get_item().get_dataItem()["pln_fnd_id"]);
        }

        function rgPlanProviderNetwork_OnGridCreated(sender, args) {
            var decidedHt = 300;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (scrollArea != null) {
                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 30 + "px";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                }
            }
        }

        function OnKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                if (sender.innerHTML != "") {
                    $find("<%= rbtnSearch1.ClientID %>").click();
                    sender.focus();
                }
                else {
                    EmptyProviderPlanGrid();
                    sender.focus();
                }
            }
        }

        function rwFindGrpnum_OnClientShow(sender, args) {
            rgPlanProviderNetwork_OnGridCreated($find("<%= rgPlanProviderNetwork.ClientID %>"), '');
        }


    </script>
</telerik:RadScriptBlock>
