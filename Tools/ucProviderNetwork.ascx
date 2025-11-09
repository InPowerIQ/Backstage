<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderNetwork.ascx.vb"
    Inherits="Tools_ucProviderNetwork" %>
<telerik:RadAjaxManagerProxy ID="rampProvNET" runat="server">
</telerik:RadAjaxManagerProxy>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbProvNet" runat="server">
    <script type="text/javascript">
        function rgProviderNetwork_GridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (scrollArea != null) {

                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (300 * 0.67) + "px";
                }

            }

        }
        function rgProviderNetwork_OnCommand(sender, args) {
            if (document.getElementById("<%= hfPtyProviderNetwork.ClientID %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);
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
<table width="1000px" runat="server">
    <tr>
        <td>
            <asp:HiddenField ID="hfPtyProviderNetwork" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgProviderNetwork" runat="server" DataSourceID="edsProviderNetwork"
                AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AutoGenerateColumns="False"
                AllowFilteringByColumn="true">
                <ValidationSettings ValidationGroup="vgProvNetwork" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgProviderNetwork_GridCreated" OnCommand="rgProviderNetwork_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRV_NET_ID" DataSourceID="edsProviderNetwork"
                    CommandItemDisplay="Top" EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Network" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                            CancelText="Cancel" UniqueName="EditProvdateColumn" HeaderStyle-Width="5px">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" HeaderText="Party Num" AutoPostBackOnFilter="true"
                            AllowFiltering="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70px"
                            FilterControlAltText="Filter PARTIES.PTY_NUM column ">
                            <ItemTemplate>
                                <asp:Label ID="lbldispPtyNum" runat="server" Text='<%# Eval("PARTIES.PTY_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbPartyNum" runat="server" DataValueField="PTY_ID" MarkFirstMatch="true"
                                    AppendDataBoundItems="true" Width="250px" DropDownWidth="400px" EmptyMessage="select"
                                    DataTextField="PTY_NUM" AllowCustomText="false" DataSourceID="sdsNetworkView"
                                    Filter="StartsWith" OnClientKeyPressing="rcbPartyNum_OnClientKeyPressing" EnableLoadOnDemand="true"
                                    SelectedValue='<%# Bind("PTY_ID_NETWORK") %>'>
                                    <HeaderTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Pty Num"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 250px;">
                                                    <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblProvClassCodeItem" runat="server" Text='<%#Eval("PTY_NUM")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 250px;">
                                                    <asp:Label ID="lblProvClassDescItem" runat="server" Text='<%#Eval("NAME")%>' SkinID="NoBold">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPartyType" runat="server" SkinID="NoBold" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                </asp:Label>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Effective Date"
                            FilterControlWidth="140px" AutoPostBackOnFilter="true" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpProvEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput ID="DateInput2" runat="server" TabIndex="108">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManProvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvProvEffDate" runat="server" ControlToValidate="rdpProvEffDate"
                                    ErrorMessage="Please enter Effective Date" ForeColor="Red" ValidationGroup="vgProvNetwork"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbldispEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="25px" />
                            <ItemStyle Width="25px" VerticalAlign="Top" HorizontalAlign="Center" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Termination Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="140px">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpProvTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput ID="DateInput1" runat="server" TabIndex="108">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpProvEffDate"
                                    ErrorMessage="</br>Term date must be greater than effective date</br>" Display="Dynamic"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpProvTermDate" ForeColor="Red"
                                    ValidationGroup="vgProvNetwork" Type="Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbldispTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="25px" />
                            <ItemStyle Width="25px" VerticalAlign="Top" HorizontalAlign="Center" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="columnDeletePartyNum" ConfirmText="Are you sure want to delete?">
                            <HeaderStyle Width="5%" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" Width="5%" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsProviderNetwork" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="PROVIDER_NETWORKS"
                Include="PARTIES">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderNetwork" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderNetwork" Name="PTY_ID_PROVIDER" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsNetworkView" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand=" SELECT
                                              nv.pty_id  
                                            , nv.pty_num
                                            , nv.name    
                                      FROM
                                              network_view nv
                                    ORDER BY
                                              nv.name
                                              ,nv.pty_num"></asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblProvErrMsg" runat="server" SkinID="clserror"></asp:Label>
        </td>
    </tr>
</table>
