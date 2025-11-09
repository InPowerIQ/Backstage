<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucIRSPayeeMaster.ascx.vb"
    Inherits="Tools_ucIRSPayee" %>
<telerik:RadAjaxLoadingPanel ID="ralpIRSPayeeSearch" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwIRSPayeeSearch" runat="server" Title="IRS Payees" VisibleStatusbar="false"
    Width="660px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientShow="OnClientShow" OnClientClose="rwIRSPayeeSearch_OnClientClose">
    <ContentTemplate>
        <table id="tblIRSPayeeSearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblTIN" runat="server" Text="TIN : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPayeeTin" runat="server" Width="145px" MaxLength="9" TabIndex="51" 
                        onkeydown="return IRSPayeeTextBoxKeyPress(this);">
                    </telerik:RadTextBox>
                </td>
                <td style="white-space: nowrap">
                    <asp:Label ID="lblFirstPayeeName" runat="server" Text="First Payee Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstPayee" runat="server" Width="145px" TabIndex="52"  onkeydown="return IRSPayeeTextBoxKeyPress(this);"
                        MaxLength="40" >
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="white-space: nowrap">
                    <asp:Label ID="lblSecondName" runat="server" Text="Second Payee Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSecondPayee" runat="server" Width="145px" TabIndex="53" 
                        MaxLength="40" onkeydown="return IRSPayeeTextBoxKeyPress(this);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbIRSFind" runat="server" Text="Find" AutoPostBack="false"
                        ToolTip="Find" OnClientClicked="rbIRSFind_OnClientClicked" TabIndex="54">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgIRSPayee" runat="server" AllowSorting="true" AllowPaging="false"
                        AutoGenerateColumns="false" Width="620px" Font-Size="8pt" EnableViewState="false"
                        TabIndex="5" PagerStyle-AlwaysVisible="true" PageSize="50" PagerStyle-Mode="NumericPages"
                        PagerStyle-PageButtonCount="10">
                        <ClientSettings ClientEvents-OnCommand="rgIRSPayee_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnGridCreated="rgIRSPayees_OnGridCreated"
                            ClientEvents-OnRowSelected="SelectedIrsPayee">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="TIN" DataField="payee_tin" SortExpression="payee_tin"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Year" DataField="irs_year" SortExpression="irs_year"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" UniqueName="irs_year" HeaderStyle-Wrap="false" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Payee Name" DataField="first_payee_name"
                                    SortExpression="first_payee_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Second Payee Name" DataField="second_payee_name"
                                    SortExpression="second_payee_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Pty ID" UniqueName="irs_payee_id" DataField="IRS_PAYEE_ID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" Visible="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPayeeSearch" runat="server">
    <script type="text/javascript">

        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

        function OnClientShow(sender, args) {

        }

        function ucIRSSearch() {
            $find("<%= rtbPayeeTin.ClientID %>").set_value("");
            $find("<%= rtbFirstPayee.ClientID %>").set_value("");
            $find("<%= rtbSecondPayee.ClientID %>").set_value("");
            $find("<%= rwIRSPayeeSearch.ClientID %>").show();
            EmptyIRSGrid();

        }

        function rgIRSPayee_OnCommand(sender, args) {
            BindIRSGrid();
            args.set_cancel(true);
        }

        function rgIRSPayees_OnGridCreated(sender, args) {
            var decidedHt = 300;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }

        function SelectedIrsPayee(sender, args) {
            ReturnSelectedPayee(args.get_item().get_dataItem()["IRS_PAYEE_ID"], args.get_item().get_dataItem()["payee_tin"]);
            $find("<%= rwIRSPayeeSearch.ClientID %>").close();
        }

        function rbIRSFind_OnClientClicked(sender, args) {
            BindIRSGrid();
        }

        function BindIRSGrid() {
            $find("<%= ralpIRSPayeeSearch.ClientID %>").show("<%=rgIRSPayee.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgIRSPayee.ClientID %>").get_masterTableView();

            if ($find("<%= rtbPayeeTin.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND payee_tin like '" + $find("<%= rtbPayeeTin.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbFirstPayee.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND FIRST_PAYEE_NAME like '" + $find("<%= rtbFirstPayee.ClientID %>").get_value() + "%'";
            }


            if ($find("<%= rtbSecondPayee.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND SECOND_PAYEE_NAME like '" + $find("<%= rtbSecondPayee.ClientID %>").get_value() + "%'";
            }

            pageIndex = masterTableView.get_currentPageIndex();
            masterTableView.clearSelectedItems();
            wsClaims.GetIRSList(masterTableView.get_sortExpressions().toString(), filterCond, GetIRSListSuccess, GetIRSListFailure);

        }

        var pageIndex = "";
        function GetIRSListSuccess(IRSList) {
            var rgIRSPayee = $find("<%= rgIRSPayee.ClientID %>").get_masterTableView();
            if (IRSList.length > 0) {
                if (IRSList[0].ErrMsg == "SUCCESS") {
                    rgIRSPayee.set_virtualItemCount(IRSList[0].RowCount);
                    rgIRSPayee.set_dataSource(IRSList);

                    rgIRSPayee.dataBind();

                }
                else {
                    alert(IRSList[0].ErrMsg);
                }
            }
            else {
                EmptyIRSGrid();
            }
            $find("<%= rwIRSPayeeSearch.ClientID %>").set_height(document.getElementById("<%= tblIRSPayeeSearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbPayeeTin.ClientID %>").focus();
            $find("<%= ralpIRSPayeeSearch.ClientID %>").hide("<%= rgIRSPayee.ClientID %>");
            return false;
        }

        function GetIRSListFailure(result) {
            $find("<%= ralpIRSPayeeSearch.ClientID %>").hide("<%= rgIRSPayee.ClientID %>");
            alert(result.get_message());
        }

        function EmptyIRSGrid() {
            $find("<%= rgIRSPayee.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgIRSPayee.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgIRSPayee.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwIRSPayeeSearch.ClientID %>").set_height(document.getElementById("<%= tblIRSPayeeSearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbPayeeTin.ClientID %>").focus();
        }

        function IRSPayeeTextBoxKeyPress(sender) {
        if (event.keyCode == 13 || event.keyCode == 10) {
            if (document.activeElement.className == "riTextBox riFocused riHover")
                document.activeElement.blur();
            if (document.activeElement.className == "riTextBox riFocused") {
            
                document.activeElement.blur();
            }
            if (document.activeElement.className == "rgFilterBox") {
                document.activeElement.control.get_element().blur();
            }
            setTimeout(function () {
                BindIRSGrid();
            }, 50);
            return false;
              
            }
        }

        function rwIRSPayeeSearch_OnClientClose(sender, args) {
            $find("<%= rgIRSPayee.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgIRSPayee.ClientID %>").get_masterTableView().dataBind();
        }
    </script>
</telerik:RadScriptBlock>
