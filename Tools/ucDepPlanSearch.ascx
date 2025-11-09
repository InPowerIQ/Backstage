<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDepPlanSearch.ascx.vb"
    Inherits="Tools_ucDepPlanSearch" %>
<asp:HiddenField ID="hfDepPlanGrpID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpDepPlans" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwDepPlandates" runat="server" Title="Plans" Width="700px"
    Height="400px" Behaviors="Move,close" Opacity="100" VisibleStatusbar="false">
    <ContentTemplate>
        <table id="tbDeplPlansdate" runat="server" width="100%">
            <tr>
                <td>
                    <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPlnNum" runat="server" TabIndex="1" Style="text-transform: uppercase"
                        onkeydown="return PlanTextBoxEnter(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date : "></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpPlnEffDete" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                        Width="120px" onkeydown="return PlanTextBoxEnter(this, event);">
                        <DateInput ID="diPlnEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbDepPlanFind" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicked="rbDepPlanFind_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadGrid ID="rgDepPlans" runat="server" CellSpacing="0" GridLines="None"
                        Width="650px">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnRowSelected="SelectDepPlan" OnGridCreated="rgDepPlans_OnGridCreated"
                                OnCommand="function(){}" />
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
                                <telerik:GridBoundColumn DataField="Description" HeaderText="Description" UniqueName="DESCRIPTION">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="220px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="220px" Wrap="false" />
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
                                <telerik:GridTemplateColumn DataField="Non_billable_flag" HeaderText="Not Bill?"
                                    UniqueName="NON_BILLABLE_FLAG">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbNotBill" runat="server" Enabled="false" /></ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbDepPlanSearch" runat="server">
    <script type="text/javascript">
        var l_parentCtrlID = "";
        function ucDepPlanSearch(DepPlnGrid) {
            $find("<%=rwDepPlandates.ClientID %>").show();
            $find("<%= rtbPlnNum.ClientID %>").set_value("");
            BindDepPlans()

        }

        function PlanTextBoxEnter(sender, event) {
            if (event.keyCode == 13 || event.keyCode == 10) {
            }
        }

        function rbDepPlanFind_OnClientClicked(sender, args) {

            BindDepPlans();
        }

        function BindDepPlans() {
            $find("<%=ralpDepPlans.ClientID %>").show("<%=rgDepPlans.ClientID %>");
            var filterCond = "";
            var MasterValue = $find("<%=rgDepPlans.ClientID %>").get_masterTableView();

            if ($find("<%= rtbPlnNum.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND UPPER(TRIM(Pln_num)) like '" + $find("<%= rtbPlnNum.ClientID %>").get_value() + "%'";

            }
            wsBackStage.GetPlans(document.getElementById("<%= hfDepPlanGrpID.ClientID %>").value, MasterValue.get_sortExpressions().toString(), filterCond, GetDepPlansSuccess, GetDepPlansFailure);

        }
        function GetDepPlansSuccess(PlanList) {
            var rgDepPlans = $find("<%=rgDepPlans.ClientID %>").get_masterTableView();
            if (PlanList.length > 0) {
                if (PlanList[0].ErrMsg == "SUCCESS") {
                    rgDepPlans.set_virtualItemCount(PlanList[0].RowCount);
                    rgDepPlans.set_dataSource(PlanList);
                    rgDepPlans.dataBind();
                }
                else {
                    alert(PlanList[0].ErrMsg);
                }
            }
            else {
                EmptyDepGrid();
            }
            $find("<%= rwDepPlandates.ClientID %>").set_height(document.getElementById("<%= tbDeplPlansdate.ClientID %>").clientHeight + 50);
            $find("<%= rtbPlnNum.ClientID %>").focus();
            $find("<%=ralpDepPlans.ClientID %>").hide("<%=rgDepPlans.ClientID %>");
            return false;
        }

        function GetDepPlansFailure(result) {
            $find("<%= ralpDepPlans.ClientID %>").hide("<%=rgDepPlans.ClientID %>");
            alert("Problem in reterieving Plans List. Please contact Administrator");
        }
        function EmptyDepGrid() {
            $find("<%=rgDepPlans.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%=rgDepPlans.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwDepPlandates.ClientID %>").set_height(document.getElementById("<%= tbDeplPlansdate.ClientID %>").clientHeight + 50);
            return false;
        }

        function SelectDepPlan(sender, args) {
            $find("<%= rgDepPlans.ClientID %>").clearSelectedItems();
            $find("<%= rwDepPlandates.ClientID %>").close();
            ucDepPlanSearchReturn(l_parentCtrlID, args.get_item().get_dataItem()["PLN_ID"], args.get_item().get_dataItem()["Pln_Num"], args.get_item().get_dataItem()["Effective_Date"], args.get_item().get_dataItem()["Termination_date"],
            args.get_item().get_dataItem()["Description"], args.get_item().get_dataItem()["Non_Billable_flag"]);
        }

        function rgDepPlans_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (sender.get_id() == "rgDepPlans") {
                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (300 * 0.67) + "px";
                }
            }

        }
    </script>
</telerik:RadScriptBlock>
