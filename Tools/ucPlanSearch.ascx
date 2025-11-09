<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanSearch.ascx.vb"
    Inherits="ucPlanSearch" %>
<asp:HiddenField ID="hfPlanSeaGrpID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpPlans" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwplandates" runat="server" Title="Plans" Width="700px" Height="400px"
    Behaviors="Move,close" Opacity="100" VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tblPlansdate" runat="server" width="100%">
            <tr>
                <td>
                    <asp:Label ID="lblPlanNum" runat="server" Text="Plan Num : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPlanNum" runat="server" TabIndex="11" Style="text-transform: uppercase"
                        onkeydown="return PlanTextBoxEnter(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date : "></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpPlnEffDete" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                        Width="120px" onkeydown="return PlanTextBoxEnter(this, event);">
                        <DateInput ID="diPlnEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="12">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPlanFind" runat="server" Text="Find" AutoPostBack="false" TabIndex="13"
                        OnClientClicked="rbPlanFind_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadGrid ID="rgPlanNum" runat="server" CellSpacing="0" GridLines="None" Width="650px"
                        AllowAutomaticInserts="true" PageSize="1000">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnRowSelected="SelectPlan" OnRowDataBound="rgPlanNum_OnRowDataBound"
                                OnCommand="function(){}" OnGridCreated="rgPlanNum_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID">
                            <Columns>
                                <telerik:GridClientSelectColumn FilterControlAltText="Filter column column" UniqueName="column">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle Width="50px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Plan Num" DataField="Pln_Num">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" HeaderText="Plan Description" UniqueName="DESCRIPTION">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Effective_Date" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Termination_date" DataType="System.DateTime"
                                    HeaderText="Term Date" UniqueName="TERMINATION_DATE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Non_Billable_flag" HeaderText="Not Bill?"
                                    AllowSorting="true" SortExpression="Non_Billable_flag" UniqueName="Non_Billable_flag">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbNonBillable" runat="server" Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="80px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPlanSearch" runat="server">
    <script type="text/javascript">
        var l_parentCtrlID = "";
        function ucPlanSearch(ParentCtrlID) {
            $find("<%=rwplandates.ClientID %>").show();
            $find("<%= rtbPlanNum.ClientID %>").set_value("");
            $find("<%= rdpPlnEffDete.ClientID%>").set_selectedDate(null);
            BindPlans();
        }

        function rgPlanNum_OnRowDataBound(sender, args) {
            var cbNonBillable = args.get_item().findElement("cbNonBillable");
            if (cbNonBillable != null) {
                if (args.get_dataItem()["Non_Billable_flag"] == "Y")
                    cbNonBillable.checked = true;
                else
                    cbNonBillable.checked = false;
            }
        }

        function PlanTextBoxEnter(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
            }
        }

        function rbPlanFind_OnClientClicked(sender, args) {
            BindPlans();

        }

        function BindPlans() {
            $find("<%=ralpPlans.ClientID %>").show("<%=rgPlanNum.ClientID %>");

            var filterCond = "";
            var MasterValue = $find("<%=rgPlanNum.ClientID %>").get_masterTableView();

            if ($find("<%= rtbPlanNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND UPPER(TRIM(Pln_num)) like '" + $find("<%= rtbPlanNum.ClientID %>").get_value() + "%'";

            }
            if ($find("<%= rdpPlnEffDete.ClientID%>").get_selectedDate() != null) {
                filterCond = filterCond + " AND Effective_date  = '" + $find("<%= rdpPlnEffDete.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
            }
            wsBackStage.GetPlans(document.getElementById("<%= hfPlanSeaGrpID.ClientID %>").value, MasterValue.get_sortExpressions().toString(), filterCond, GetPlansSuccess, GetPlansFailure);
        }
        function GetPlansSuccess(PlanList) {
            var rgPlanNum = $find("<%=rgPlanNum.ClientID %>").get_masterTableView();
            if (PlanList.length > 0) {
                if (PlanList[0].ErrMsg == "SUCCESS") {
                    rgPlanNum.set_virtualItemCount(PlanList[0].RowCount);
                    rgPlanNum.set_dataSource(PlanList);
                    rgPlanNum.dataBind();
                    rgPlanNum_OnGridCreated($find("<%= rgPlanNum.ClientID %>"), '');
                }
                else {
                    alert(PlanList[0].ErrMsg);
                }
            }
            else {
                EmptyPlanGrid();
            }
            $find("<%= rtbPlanNum.ClientID %>").focus();
            $find("<%=ralpPlans.ClientID %>").hide("<%=rgPlanNum.ClientID %>");
            return false;
        }

        function GetPlansFailure(result) {
            $find("<%= ralpPlans.ClientID %>").hide("<%=rgPlanNum.ClientID %>");
            alert("Problem in reterieving Plans List. Please contact Administrator");
        }
        function EmptyPlanGrid() {
            var rgPlanNum = $find("<%=rgPlanNum.ClientID %>").get_masterTableView();
            rgPlanNum.set_virtualItemCount(0);
            rgPlanNum.set_dataSource(new Array());
            rgPlanNum.dataBind();
            rgPlanNum_OnGridCreated($find("<%= rgPlanNum.ClientID %>"), '');
        }

        function SelectPlan(sender, args) {
            $find("<%= rgPlanNum.ClientID %>").clearSelectedItems();
            $find("<%= rwplandates.ClientID %>").close();
            ucPlanSearchReturn(l_parentCtrlID, args.get_item().get_dataItem()["PLN_ID"], args.get_item().get_dataItem()["Pln_Num"], args.get_item().get_dataItem()["Effective_Date"], args.get_item().get_dataItem()["Termination_date"],
            args.get_item().get_dataItem()["Description"], args.get_item().get_dataItem()["Pln_fnd_typ_code"], args.get_item().get_dataItem()["Non_Billable_flag"], args.get_item().get_dataItem()["SalaryReqFlag"]);
        }

        function rgPlanNum_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (220 > dataHeight) {
                scrollArea.style.height = dataHeight + "px";
            }
            else {
                scrollArea.style.height = "300px";
            }
            if ($find("<%= rwplandates.ClientID %>") != null) {
                $find("<%= rwplandates.ClientID %>").set_height(document.getElementById("<%= tblPlansdate.ClientID %>").clientHeight + 60 + "px");
            }
        }
    </script>
</telerik:RadScriptBlock>
