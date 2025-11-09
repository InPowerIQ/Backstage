<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderAlias.ascx.vb"
    Inherits="Tools_ucProviderAlias" %>
<telerik:RadAjaxManagerProxy ID="rampProvAlias" runat="server">
</telerik:RadAjaxManagerProxy>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbProvAlias" runat="server">
    <script type="text/javascript">

        function rcbProviderAliasCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            var senderID = sender.get_element().id;
            var lblDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbProviderAliasType", "lblProvClasDesc")).innerHTML = lblDesc;
        }


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function PreventBackSpaceTemp(sender, e) {

            if (sender.readOnly) {
                var evt = e || window.event;
                if (evt) {
                    var keyCode = evt.charCode || evt.keyCode;
                    if (keyCode === 8) {
                        if (evt.preventDefault) {
                            evt.preventDefault();
                        } else {
                            evt.returnValue = false;
                        }
                    }
                }
            }
        }

        function rcbProviderAliasType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rgAlias_GridCreated(sender, args) {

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

        function rgAlias_OnCommand(sender, args) {

            if (document.getElementById("<%= hfPtyProviderAlias.ClientID %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);
            }

        }

        function rcbProviderAliasType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblAlias" width="1000px" runat="server" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfPtyProviderAlias" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgAlias" runat="server" DataSourceID="edsAlias" AllowAutomaticInserts="true"
                Width="1000px" AllowFilteringByColumn="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                AutoGenerateColumns="false">
                <ValidationSettings ValidationGroup="vgProviderAlias" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgAlias_GridCreated" OnCommand="rgAlias_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PTY_ALS_ID,PTY_ID" DataSourceID="edsAlias"
                    CommandItemDisplay="Top" EditMode="InPlace">
                    <NoRecordsTemplate>
                        <center>
                            No records to be displayed</center>
                    </NoRecordsTemplate>
                    <CommandItemSettings AddNewRecordText="Add Alias" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                            CancelText="Cancel" UniqueName="EditProvAliasColumn" HeaderStyle-Width="5px">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE column"
                            DataField="PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE" HeaderText="Alias Type" UniqueName="PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" SortExpression="PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE"
                            FilterControlWidth="80px">
                            <ItemTemplate>
                                <asp:Label ID="lblProvClassCode" runat="server" SkinID="NoBold" Text='<%# Eval("PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE") %>'>
                                </asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbProviderAliasType" runat="server" DataSourceID="edsAliasTypes"
                                    MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbProviderAliasCode_OnClientSelectedIndexChanged"
                                    DropDownWidth="500px" DataTextField="PTY_ALS_TYP_CODE" DataValueField="PTY_ALS_TYP_ID"
                                    Filter="StartsWith" OnClientKeyPressing="rcbProviderAliasType_OnClientKeyPressing"
                                    SelectedValue='<%# Bind("PTY_ALS_TYP_ID") %>' EmptyMessage="Select" HighlightTemplatedItems="true"
                                    Width="120px" TabIndex="1">
                                    <HeaderTemplate>
                                        <table width="420px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblProvClassCodeHdr" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 350px;">
                                                    <asp:Label ID="lblProvClassDescHdr" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblProvClassCodeItem" runat="server" Text='<%#Eval("PTY_ALS_TYP_CODE")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 325px;">
                                                    <asp:Label ID="lblProvClassDescItem" runat="server" Text='<%#Eval("DESCRIPTION")%>'
                                                        SkinID="NoBold">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblProCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvProvClassCode" runat="server" Display="Dynamic"
                                    ControlToValidate="rcbProviderAliasType" ErrorMessage="Please select Code" ForeColor="Red"
                                    ValidationGroup="vgProviderAlias"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Description" FilterControlAltText="Filter PARTY_ALIAS_TYPES.DESCRIPTION column"
                            DataField="PARTY_ALIAS_TYPES.DESCRIPTION" UniqueName="PARTY_ALIAS_TYPES.DESCRIPTION"
                            AutoPostBackOnFilter="true" FilterControlWidth="150px" CurrentFilterFunction="StartsWith"
                            SortExpression="PARTY_ALIAS_TYPES.DESCRIPTION">
                            <ItemTemplate>
                                <asp:Label ID="lblProvDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PARTY_ALIAS_TYPES.DESCRIPTION") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblProvClasDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PTY_ALIAS" FilterControlAltText="Filter PTY_ALIAS column"
                            AutoPostBackOnFilter="true" HeaderText="Alias" SortExpression="PTY_ALIAS" UniqueName="PTY_ALIAS"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAlias" runat="server" TabIndex="2" Text='<%# Bind("PTY_ALIAS") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20" Width="80%" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblValAlias" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                <asp:RequiredFieldValidator ID="rfvASODescription" runat="server" ControlToValidate="rtbAlias"
                                    ForeColor="Red" ValidationGroup="vgProviderAlias" ErrorMessage="Please enter Alias"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAlias" runat="server" Text='<%# Eval("PTY_ALIAS") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="columnDeleteCode" ConfirmText="Are you sure want to delete?">
                            <HeaderStyle Width="5px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" Width="5px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsAlias" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PARTY_ALIAS" Include="PARTY_ALIAS_TYPES">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAlias" PropertyName="Value" DbType="Int32"
                        Name="PTY_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAlias" Name="PTY_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAlias" Name="PTY_ID" DbType="Int32"
                        PropertyName="Value" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsAliasTypes" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableFlattening="False" EntitySetName="PARTY_ALIAS_TYPES" Select="it.[PTY_ALS_TYP_ID],it.[PTY_ALS_TYP_CODE],it.[DESCRIPTION]"
                OrderBy="it.PTY_ALS_TYP_CODE ASC">
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblProvErrMsg" runat="server" SkinID="clserror"></asp:Label>
        </td>
    </tr>
</table>
