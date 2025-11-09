<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupPlanSearch.ascx.vb"
    Inherits="Tools_ucGroupPlanSearch" %>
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
                    <telerik:RadTextBox ID="rtbGrpNum" runat="server" TabIndex="1" ClientEvents-OnKeyPress="CopyTextBoxKeyPress" Width="120px">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="2" ClientEvents-OnKeyPress="CopyTextBoxKeyPress" Width="180px">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPlanNum" runat="server" TabIndex="3" ClientEvents-OnKeyPress="CopyTextBoxKeyPress" Width="120px">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr id="trPlanCode" runat="server">
                <td>
                    <asp:Label ID="lblPlnCode" runat="server" Text="Plan Type"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbPlanTypeCde" runat="server" DataSourceID="edsPlnTypes"
                        HighlightTemplatedItems="true" OnClientKeyPressing="rcbPlanTypeCde_OnClientKeyPressing"
                        TabIndex="4" AppendDataBoundItems="true" DataTextField="PLN_TYP_CODE" Width="120px"
                        DataValueField="PLN_TYP_ID" DropDownWidth="120px" EmptyMessage="Select" MarkFirstMatch="true"
                        Filter="StartsWith">
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td colspan="6" align="center">
                    <telerik:RadButton ID="rbCpyFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbCpyFind_OnClientClicked" TabIndex="5">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="6">
                    <telerik:RadGrid ID="rgCpySearch" runat="server" AllowSorting="true" AllowPaging="false"
                        AutoGenerateColumns="false" Font-Size="8pt" EnableViewState="false" TabIndex="6">
                        <ClientSettings ClientEvents-OnCommand="rgCpySearch_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="rgCpySearch_OnRowSelected"
                            ClientEvents-OnGridCreated="rgCpySearch_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ClientDataKeyNames="grp_id,pln_id" AllowMultiColumnSorting="true" CommandItemDisplay="None">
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
                                <telerik:GridBoundColumn HeaderText="Plan Num" DataField="PlanNum" SortExpression="PlanNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Description" DataField="Description" SortExpression="Description"
                                    UniqueName="Description" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Eff Date" DataField="EffDate" SortExpression="EffDate"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" DataFormatString="{0:dd-MMM-yy}">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Effe Date" DataField="EffeDate" SortExpression="EffeDate"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    Visible="false" ItemStyle-Wrap="false" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="0px"
                                    ItemStyle-Width="0px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Term Date" DataField="TermDate" SortExpression="TermDate"
                                    DataFormatString="{0:dd-MMM-yy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                    ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="TerminationDate" DataField="TerminationDate"
                                    SortExpression="TerminationDate" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" Visible="false" ItemStyle-Wrap="false" DataFormatString="{0:MM-dd-yyyy}"
                                    HeaderStyle-Width="0px" ItemStyle-Width="0px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Status" DataField="Status" SortExpression="Status"
                                    UniqueName="Status" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Code" DataField="Code" SortExpression="Code"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="PlanCode">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="NewPlan EffDate" DataField="NewEffDate" SortExpression="NewEffDate"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="NewPlan TermDate" DataField="NewTermDate" SortExpression="NewTermDate"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="SecInsFlag" Display="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsPlnTypes" runat="server" ConnectionString="name=SetupPlanModel"
                        DefaultContainerName="SetupPlanModel" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbCpySearch" runat="server">
    <script type="text/javascript">

        function rgCpySearch_OnCommand(sender, args) {
            BindPartyGrid();
            args.set_cancel(true);
        }

        function rgCpySearch_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }

        var startPos = "";
        var endPos = "";
        var scrollPos = "";

        function rgCpySearch_OnScroll(sender, args) {
            scrollPos = args.scrollTop;
            var perRecHeight = 25;
            startPos = Math.floor(args.scrollTop / perRecHeight) + 1;
            endPos = startPos + 10;
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "";
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "Scroll Top - " + scrollPos + " | Start - " + startPos + "End - " + endPos;

        }

        function rgCpySearch_OnRowSelected(sender, args) {
            $find("<%= rwCpySearch.ClientID %>").close();
            if (document.getElementById("<%= hfSetupPlan.ClientID %>").value == "YES") {
                ReturnSelectedPlan(args.get_item().get_dataItem()["PlnClmInfoId"], args.get_item().get_dataItem()["GrpID"], args.get_item().get_dataItem()["PlnID"], args.get_item().get_dataItem()["GroupNum"], args.get_item().get_dataItem()["Name"], args.get_item().get_dataItem()["Code"], args.get_item().get_dataItem()["EffDate"], args.get_item().get_dataItem()["TermDate"], args.get_item().get_dataItem()["PlanNum"], args.get_item().get_dataItem()["Description"], args.get_item().get_dataItem()["pln_fnd_typ_code"], args.get_item().get_dataItem()["SecInsFlag"]);
            } else {
                ReturnSelectedPlan(args.get_item().get_dataItem()["GroupNum"], args.get_item().get_dataItem()["Name"], args.get_item().get_dataItem()["PlanNum"], args.get_item().get_dataItem()["Description"], args.get_item().get_dataItem()["EffeDate"], args.get_item().get_dataItem()["TerminationDate"], args.get_item()._dataItem.Code, args.get_item()._dataItem.NewEffDate, args.get_item()._dataItem.NewTermDate, args.get_item().get_dataItem()["GrpID"], args.get_item().get_dataItem()["PlnID"]);
            }
        }

        function rbCpyFind_OnClientClicked(sender, args) {
            BindPartyGrid();
        }


        function ucGroupPlanSearch(context) {
            ContextSearch = context;
            if (context == "COPY") {
                $find("<%= rtbGrpNum.ClientID  %>").set_value("");
                $find("<%= rtbName.ClientID  %>").set_value("");
                $find("<%= rtbPlanNum.ClientID  %>").set_value("");
                $find("<%= rwCpySearch.ClientID %>").show();

            }
            else if (context == "RENEW" || context == "SETUP") {
                $find("<%= rtbGrpNum.ClientID  %>").set_value("");
                $find("<%= rtbName.ClientID  %>").set_value("");
                $find("<%= rtbPlanNum.ClientID  %>").set_value("");
                document.getElementById("<%= trPlanCode.ClientID %>").style.display = "none";
                $find("<%= rwCpySearch.ClientID %>").show();
            }
            EmptyGrid(context);
        }

        function BindPartyGrid() {    
            $find("<%= ralpCopySearch.ClientID %>").show("<%= rgCpySearch.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgCpySearch.ClientID %>").get_masterTableView();
            if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND GroupNum like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND Name like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbPlanNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND PlanNum like '" + $find("<%= rtbPlanNum.ClientID %>").get_value() + "%'";
            }


            if ($find("<%= rcbPlanTypeCde.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND Code like '" + $find("<%= rcbPlanTypeCde.ClientID %>").get_text() + "%'";
            }
            pageIndex = masterTableView.get_currentPageIndex();
            if (document.getElementById("<%= hfSetupPlan.ClientID %>").value == "YES") {
                wsClaims.GetPlan(masterTableView.get_sortExpressions().toString(), filterCond, GetCpyListSuccess, GetCpyListFailure);
            } else {               
                wsGroups.GetCopyPlan(masterTableView.get_sortExpressions().toString(), filterCond, GetCpyListSuccess, GetCpyListFailure);
            }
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
                    if (ContextSearch == "RENEW") {
                        var PlanCode = rgCpySearch.getColumnByUniqueName("PlanCode");
                        rgCpySearch.hideColumn(PlanCode.get_element().cellIndex);

                    }
                    else if (ContextSearch == "SETUP") {             
                        var table = $find('<%= rgCpySearch.ClientID %>').get_masterTableView();
                        var PlanCode = table.getColumnByUniqueName("PlanCode");
                        var Status = table.getColumnByUniqueName("Status");
                        table.hideColumn(PlanCode.get_element().cellIndex);
                        table.hideColumn(Status.get_element().cellIndex);
                    }
                }
                else if (cpyList[0].ErrMsg == "NORECORD") {
                    EmptyGrid();
                }
                else {
                    alert(cpyList[0].ErrMsg);
                }
            }
            else {
                EmptyGrid();
            }
            $find("<%= rwCpySearch.ClientID %>").set_height(document.getElementById("<%= tblCpySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbGrpNum.ClientID %>").focus();
            $find("<%= ralpCopySearch.ClientID %>").hide("<%= rgCpySearch.ClientID %>");
            return false;
        }

        function GetCpyListFailure(result) {
            $find("<%= ralpCopySearch.ClientID %>").hide("<%= rgCpySearch.ClientID %>");
            alert(result.get_message());
        }

        function EmptyGrid(context) {

            $find("<%= rgCpySearch.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgCpySearch.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwCpySearch.ClientID %>").set_height(document.getElementById("<%= tblCpySearch.ClientID %>").clientHeight + 50);
            $find("<%= rtbGrpNum.ClientID %>").focus();

            if (context == "SETUP") {
                var table = $find('<%= rgCpySearch.ClientID %>').get_masterTableView();
                var PlanCode = table.getColumnByUniqueName("PlanCode");
                var Status = table.getColumnByUniqueName("Status");
                table.hideColumn(PlanCode.get_element().cellIndex);
                table.hideColumn(Status.get_element().cellIndex);
            }
        }

        function CopyTextBoxKeyPress(sender, event) {
            var keycode = event.get_keyCode();
            if (keycode == 13 || keycode == 10) {
//                BindPartyGrid();
                sender.set_value(sender.get_textBoxValue());
                $find("<%= rbCpyFind.ClientID %>").click();
                event.set_cancel(true);
            }
        }

        function rcbPlanTypeCde_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

    </script>
</telerik:RadScriptBlock>
