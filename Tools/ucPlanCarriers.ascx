<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanCarriers.ascx.vb"
    Inherits="Tools_ucPlanCarriers" %>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbPlanCarries" runat="server">
    <script language="javascript" type="text/javascript">

        function rgPlanCarriers_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dateHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (200 > dateHeight) {
                scrollArea.style.height = dateHeight + 0 + "px";
            }
            else {
                scrollArea.style.height = (200 * 0.67) + "px";
            }

            //while scrolling row click
            if ($find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }


        function rgPlanCarriers_OnCommand(sender, args) {
            if (args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfCarrierPlanID.ClientId %>").value == "") {
                    args.set_cancel(true);
                    alert("Please select a Plan or save if this is a new Plan");
                }
            }
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgCarriers")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfPlnCarrInitEdit.ClientId  %>").value == "Yes") {
                    alert("Please save or cancel the Plan changes");
                    args.set_cancel(true);
                }
            }
        }

        function imgAddCarrier_onClientClick(sender) {
            if (document.getElementById("<%= hfCarrierPlanID.ClientId %>").value == "") {
                alert("Please select a Plan or save if this is a new Plan");
                return false;
            }
            else if (document.getElementById("<%= hfPlnCarrInitEdit.ClientId  %>").value == "Yes") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
        }

        function rcbCarrierTypes_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbPartyNum_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }

        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblCarriers" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfCarrierPlanID" runat="server" />
            <asp:HiddenField ID="hfPlnCarrInitEdit" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgPlanCarriers" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                DataSourceID="edsCarrier" Width="100%" AutoGenerateColumns="False" AllowFilteringByColumn="false">
                <ValidationSettings ValidationGroup="vgCarriers" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgPlanCarriers_OnGridCreated" OnCommand="rgPlanCarriers_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <MasterTableView EditMode="InPlace" CommandItemDisplay="Top" AutoGenerateColumns="False"
                    DataKeyNames="PLN_CAR_ID" AllowMultiColumnSorting="true" DataSourceID="edsCarrier">
                    <RowIndicatorColumn FilterControlAltText="Filter RowIndicator coloum" Visible="true">
                    </RowIndicatorColumn>
                    <ExpandCollapseColumn FilterControlAltText="Filter ExpandColumn column" Visible="true"
                        Created="true">
                    </ExpandCollapseColumn>
                    <CommandItemSettings AddNewRecordText="Add Carriers" />
                    <CommandItemTemplate>
                        <table id="tb1PlanCarrierTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Carrier" OnClientClick="return imgAddCarrier_onClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddCarrier_onClientClick(this);"
                                        CommandName="InitInsert" Text="Add Carrier "></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkplanCarrierClearFilter" runat="server" Text="Clear Filter"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkplanCarrierShowFilt" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                            CancelText="Cancel" UniqueName="PlanCarrierEdit">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CARRIER_TYPES.CAR_TYP_CODE" SortExpression="CARRIER_TYPES.CAR_TYP_CODE"
                            UniqueName="CAR_TYP_ID" HeaderText="Carrier Type" FilterControlAltText="Filter CARRIER_TYPES.CAR_TYP_CODE coloum"
                            AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="60%">
                            <ItemTemplate>
                                <asp:Label ID="lblCarrierType" runat="server" Text='<%#Eval("CARRIER_TYPES.CAR_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbCarrierTypes" runat="server" DataSourceID="edsCarrierTyp"
                                    DataTextField="CAR_TYP_CODE" DataValueField="CAR_TYP_ID" EmptyMessage="Select"
                                    Style="text-transform: uppercase" OnClientKeyPressing="rcbCarrierTypes_OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" Filter="StartsWith"
                                    AppendDataBoundItems="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    SelectedValue='<%# Bind("CAR_TYP_ID") %>' Width="60%" TabIndex="1">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManCarType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCarTypes" runat="server" ControlToValidate="rcbCarrierTypes"
                                    ErrorMessage="Please select Carrier Type" ForeColor="Red" ValidationGroup="vgCarriers"
                                    InitialValue="" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblCarrierTypeCode" runat="server" Text='<%#Eval("CARRIER_TYPES.CAR_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22%" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Left" Width="22%" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" SortExpression="PARTIES.PTY_NUM"
                            DataType="System.String" UniqueName="PTY_NUM" HeaderText="Party Num" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                            AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="60%">
                            <ItemTemplate>
                                <asp:Label ID="lblPartyNum" runat="server" Text='<%#Eval("PARTIES.PTY_NUM")%>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbPartyNum" runat="server" DataSourceID="sdsPartyNum" DataValueField="pty_id"
                                    MarkFirstMatch="true" Filter="StartsWith" DataTextField="pty_num" AppendDataBoundItems="true"
                                    OnClientKeyPressing="rcbPartyNum_OnClientKeyPressing" Style="text-transform: uppercase"
                                    SelectedValue='<%# Bind("PTY_ID") %>' Width="60%" EmptyMessage="Select" TabIndex="2">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManCarParty" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCarParty" runat="server" ControlToValidate="rcbPartyNum"
                                    ErrorMessage="Please select Party Num" ForeColor="Red" ValidationGroup="vgCarriers"
                                    InitialValue="" Display="Dynamic"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblPartyNumber" runat="server" Text='<%#Eval("PARTIES.PTY_NUM")%>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22%" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Left" Width="22%" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            HeaderStyle-Font-Bold="true" FilterControlAltText="Filter EFFECTIVE_DATE column"
                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                            HeaderStyle-Wrap="false" ItemStyle-Wrap="false" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                            CurrentFilterFunction="EqualTo" AllowFiltering="true">
                            <ItemTemplate>
                                <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCarEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                    AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="50%">
                                    <DateInput runat="server" TabIndex="3">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManCarEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCarEffDate" runat="server" ControlToValidate="rdpCarEffDate"
                                    ErrorMessage="Please Enter Effective Date" ForeColor="Red" ValidationGroup="vgCarriers"
                                    Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Term Date" HeaderStyle-VerticalAlign="Top"
                            DataField="TERMINATION_DATE" SortExpression="TERMINATION_DATE" HeaderStyle-Wrap="false"
                            ItemStyle-VerticalAlign="Top" AllowFiltering="true" AutoPostBackOnFilter="true"
                            UniqueName="TERMINATION_DATE" CurrentFilterFunction="EqualTo" FilterControlWidth="60%"
                            ItemStyle-Wrap="false" FilterControlAltText="Filter TERMINATION_DATE column">
                            <ItemStyle VerticalAlign="Top" />
                            <ItemTemplate>
                                <asp:Label ID="lblTerminationDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCarTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                    AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="50%">
                                    <DateInput runat="server" TabIndex="4">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvTermDate" runat="server" Text="*" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" ControlToValidate="rdpCarTermDate"
                                    Display="Dynamic" ErrorMessage="Please enter Term date" ForeColor="Red" ValidationGroup="vgCarriers"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvCarTermDate" runat="server" ControlToValidate="rdpCarTermDate"
                                    ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgCarriers"
                                    Type="Date" ControlToCompare="rdpCarEffDate" ErrorMessage="Term Date should be greater than effective Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="DeleteCarrier" ConfirmTextFormatString="Are you sure you want to delete this Carrier Type- {0}?"
                            ConfirmTextFields="CARRIER_TYPES.CAR_TYP_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCarrier" runat="server" DefaultContainerName="SetupPlanDetailsModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PLAN_CARRIERS" Include="PARTIES,CARRIER_TYPES" OrderBy="it.PARTIES.PTY_NUM">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfCarrierPlanID" DbType="Int32" Name="PLN_ID" PropertyName="value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfCarrierPlanID" DbType="Int32" Name="PLN_ID" PropertyName="value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsCarrierTyp" runat="server" DefaultContainerName="SetupPlanDetailsModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                OrderBy="it.CAR_TYP_CODE" EntitySetName="CARRIER_TYPES">
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsPartyNum" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
    Pty.pty_id
    , Pty.Pty_num 
FROM
    Parties Pty
    ,Party_usages Pu
    , Party_types Pt
WHERE
     Pty.Pty_id = Pu.Pty_id
     AND Pu.Pty_typ_id=Pt.Pty_typ_id
     AND pt.Pty_Typ_code = 'CAR'
Order By
      Pty.Pty_num"></asp:SqlDataSource>
        </td>
    </tr>
</table>
