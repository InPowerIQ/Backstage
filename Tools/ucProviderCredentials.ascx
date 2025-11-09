<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderCredentials.ascx.vb"
    Inherits="Tools_ucProviderCredentials" %>
<telerik:RadAjaxManagerProxy ID="rampProvServ" runat="server">
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbProServ" runat="server">
    <script type="text/javascript">

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rgProviderCredentials_GridCreated(sender, args) {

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

        function rcbCredentials_OnClientSelectedIndexChanged(sender, eventArgs) {
            var senderID = sender.get_element().id;
            var lblCode = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbCredentials", "lblProvClasDesc")).innerHTML = lblCode;

        }

        function rgProviderCredentials_OnCommand(sender, args) {
            if (document.getElementById("<%= hfPtyProviderCredential.ClientID %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);
            }
        }

        function rcbCredentials_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblCredentials" runat="server" width="1000px">
    <tr>
        <td>
            <asp:HiddenField ID="hfPtyProviderCredential" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgProviderCredentials" runat="server" DataSourceID="edsProviderCredentials"
                AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AutoGenerateColumns="false"
                AllowFilteringByColumn="true">
                <ValidationSettings ValidationGroup="vgProvCredentials" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgProviderCredentials_GridCreated" OnCommand="rgProviderCredentials_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PC_ID" DataSourceID="edsProviderCredentials"
                    CommandItemDisplay="Top" EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Credential" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditProvCredenColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CREDENTIALS.NAME" DataType="System.String"
                            HeaderText="Name" FilterControlAltText="CREDENTIALS.NAME column" AutoPostBackOnFilter="true"
                            UniqueName="Credentailname" CurrentFilterFunction="StartsWith">
                            <ItemTemplate>
                                <asp:Label ID="lbldispPtyCre" runat="server" Text='<%# Eval("CREDENTIALS.NAME") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblNonEditCred" runat="server" SkinID="NoBold" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbCredentials" runat="server" DataTextField="NAME" DataValueField="CRE_ID"
                                    AppendDataBoundItems="true" Width="250px" DropDownWidth="400px" EmptyMessage="Select"
                                    MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbCredentials_OnClientKeyPressing"
                                    DataSourceID="sdsCredentialtype" SelectedValue='<%# Bind("CRE_ID") %>' OnClientSelectedIndexChanged="rcbCredentials_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="420px">
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Name"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 30px;">
                                                    <asp:Label ID="Label1" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblProvClassCodeItem" runat="server" Text='<%#Eval("name")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 30px;">
                                                    <asp:Label ID="lblProvClassDescItem" runat="server" Text='<%#Eval("code")%>' SkinID="NoBold">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="Label2" runat="server" Text='<%#Eval("description")%>' SkinID="NoBold">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </InsertItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Code" FilterControlAltText="Filter CREDENTIAL_TYPES.CT_CODE column"
                            DataField="CREDENTIAL_TYPES.CT_CODE" UniqueName="CREDENTIAL_TYPES.CT_CODE" FilterControlWidth="150px"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" SortExpression="CREDENTIAL_TYPES.CT_CODE">
                            <ItemTemplate>
                                <asp:Label ID="lblProvDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CREDENTIALS.CREDENTIAL_TYPES.CT_CODE") %>'
                                    TabIndex="3"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblProvClasDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="columnDeleteCode" ConfirmText="Are you sure want to delete?">
                            <HeaderStyle Width="5%" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" Width="5%" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:EntityDataSource ID="edsProviderCredentials" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="PROVIDER_CREDENTIALS"
                Include="CREDENTIALS,CREDENTIALS.CREDENTIAL_TYPES">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderCredential" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderCredential" Name="PTY_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfPtyProviderCredential" Name="CRE_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<asp:SqlDataSource ID="sdsCredentialtype" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand=" SELECT
                                             c.name name
                                             ,c.description description
                                             ,ct.ct_code code
                                             , c.cre_id
                                         FROM
                                              CREDENTIALS c 
                                            JOIN CREDENTIAL_TYPES ct ON (ct.ct_id = c.ct_id)
                                        ORDER BY
                                             ct.ct_code"></asp:SqlDataSource>
