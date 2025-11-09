<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimPlanSearch.ascx.vb"
    Inherits="Tools_ucClaimPlanSearch" %>
<telerik:RadAjaxLoadingPanel ID="ralpCopySearch" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfSetupPlan" runat="server" Value="" />
<telerik:RadWindow ID="rwCpySearch" runat="server" Title="Plans" VisibleStatusbar="false"
    Width="900px" Height="180px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblCpySearch" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGrpNum" runat="server" TabIndex="1" onkeydown="return CopyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPlanNum" runat="server" TabIndex="2" onkeydown="return CopyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" TabIndex="3" onkeydown="return CopyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
                 <td>
                    <asp:Label ID="lblPlnType" runat="server" Text="Plan Type"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPlnType" runat="server" TabIndex="3" onkeydown="return CopyTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="6" align="center">
                    <telerik:RadButton ID="rbCpyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbCpyFind_OnClientClicked" TabIndex="4">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="5">
                    <telerik:RadGrid ID="rgCpySearch" runat="server" AllowSorting="true" AllowPaging="false"
                        AutoGenerateColumns="false" Font-Size="8pt" EnableViewState="false" TabIndex="6">
                        <ClientSettings ClientEvents-OnCommand="rgCpySearch_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgCpySearch_OnRowSelected"
                            ClientEvents-OnGridCreated="rgCpySearch_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ClientDataKeyNames="grp_id,pln_id,PlnClmInfoId" AllowMultiColumnSorting="true"
                            CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="PlnID" UniqueName="PlnID" DataField="PlnID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="PlnClmInfoId" UniqueName="PlnClmInfoId" DataField="PlnClmInfoId"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="GrpID" UniqueName="GrpID" DataField="GrpID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group Num" DataField="GroupNum" SortExpression="GroupNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="Name" SortExpression="Name"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Plan Type" DataField="Code" SortExpression="Code"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="PlanCode">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Eff Date" DataField="EffDate" SortExpression="EffDate"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Term Date" DataField="TermDate" SortExpression="TermDate"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Plan Num" DataField="PlanNum" SortExpression="PlanNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbCpySearch" runat="server">
    <script type="text/javascript">

        function ucClaimPlanSearch() {
            $find("<%= rtbGrpNum.ClientID  %>").set_value("");
            $find("<%= rtbPlanNum.ClientID  %>").set_value("");
            $find("<%= rtbGrpName.ClientID  %>").set_value("");
            $find("<%= rtbPlnType.ClientID  %>").set_value("");
            $find("<%= rwCpySearch.ClientID %>").show();
            EmptyGrid();
        }

        function rgCpySearch_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }


        function rgCpySearch_OnGridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 280;
            var rwCpySearch = $find("<%=rwCpySearch.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 10 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }
            if (rwCpySearch != null) {
                rwCpySearch.set_height(document.getElementById("<%= tblCpySearch.ClientID %>").clientHeight + 70 + "px");
            }
        }

        function rgCpySearch_OnRowSelected(sender, args) {
            $find("<%= rwCpySearch.ClientID %>").close();
            ReturnSelectedPlan(args.get_item().get_dataItem()["PlnClmInfoId"], args.get_item().get_dataItem()["GrpID"], args.get_item().get_dataItem()["PlnID"], args.get_item().get_dataItem()["GroupNum"], args.get_item().get_dataItem()["Name"], args.get_item().get_dataItem()["Code"], args.get_item().get_dataItem()["EffDate"], args.get_item().get_dataItem()["TermDate"], args.get_item().get_dataItem()["PlanNum"]);
        }

        function rbCpyFind_OnClientClicked(sender, args) {
            BindPartyGrid();
        }

        function BindPartyGrid() {
            $find("<%= ralpCopySearch.ClientID %>").show("<%= rgCpySearch.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgCpySearch.ClientID %>").get_masterTableView();
            if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND GroupNum like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPlanNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND PlanNum like '" + $find("<%= rtbPlanNum.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbGrpName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND Name like '" + $find("<%= rtbGrpName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPlnType.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND Code like '" + $find("<%= rtbPlnType.ClientID %>").get_value() + "%'";
            }
            pageIndex = masterTableView.get_currentPageIndex();
            wsClaims.CopyGetPlan(masterTableView.get_sortExpressions().toString(), filterCond, GetCpyListSuccess, GetCpyListFailure);

        }

        var pageIndex = "";

        function GetCpyListSuccess(cpyList) {

            var rgCpySearch = $find("<%= rgCpySearch.ClientID %>").get_masterTableView();
            if (cpyList.length > 0) {
                if (cpyList[0].ErrMsg == "SUCCESS") {
                    rgCpySearch.set_virtualItemCount(cpyList[0].RowCount);
                    rgCpySearch.clearSelectedItems();
                    rgCpySearch.set_dataSource(cpyList);
                    rgCpySearch.dataBind();

                    //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                    var grid = $find("<%= rgCpySearch.ClientID %>");
                    var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                    for (var i = 0; i < altRow.length; i++) {
                        altRow[i].style.background = "#E0E0E0";
                    }

                    if ($find("<%= rgCpySearch.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                        var Height = $find("<%= rgCpySearch.ClientID %>").get_masterTableView().get_element().clientHeight + 110;

                        $find("<%= rgCpySearch.ClientID %>").get_element().style.height = Height + "px";
                        $find("<%= rgCpySearch.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgCpySearch.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                        $find("<%= rgCpySearch.ClientID %>").get_element().style.height = "300" + "px";
                        $find("<%= rgCpySearch.ClientID %>").repaint();
                    }
                    else if ($find("<%= rgCpySearch.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                        $find("<%= rgCpySearch.ClientID %>").get_element().style.height = $find("<%= rgCpySearch.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                        $find("<%= rgCpySearch.ClientID %>").repaint();
                    }
                }
                else {
                    alert(cpyList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= rwCpySearch.ClientID %>").set_height(document.getElementById("<%= tblCpySearch.ClientID %>").clientHeight + 50);
            $find("<%= rwCpySearch.ClientID %>").set_width(document.getElementById("<%= rgCpySearch.ClientID %>").clientWidth + 30 + "px");
            $find("<%= rtbGrpNum.ClientID %>").focus();
            $find("<%= ralpCopySearch.ClientID %>").hide("<%= rgCpySearch.ClientID %>");
            return false;
        }

        function GetCpyListFailure(result) {
            $find("<%= ralpCopySearch.ClientID %>").hide("<%= rgCpySearch.ClientID %>");
            alert(result.get_message());
        }

        function EmptyGrid() {
            var rgCpySearch = $find("<%= rgCpySearch.ClientID %>").get_masterTableView();
            rgCpySearch.clearSelectedItems();
            rgCpySearch.set_virtualItemCount(0);
            rgCpySearch.set_dataSource(new Array());
            rgCpySearch.dataBind();
            $find("<%= rgCpySearch.ClientID %>").get_element().style.height = "50" + "px";
            $find("<%= rgCpySearch.ClientID %>").repaint();
            $find("<%= rwCpySearch.ClientID %>").set_height(document.getElementById("<%= tblCpySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbGrpNum.ClientID %>").focus();
        }

        function CopyTextBoxKeyPress(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
                BindPartyGrid();
            }
        }    
    </script>
</telerik:RadScriptBlock>
