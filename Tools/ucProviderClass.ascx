<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderClass.ascx.vb"
    Inherits="Tools_ucProviderClass" %>
<telerik:RadAjaxManagerProxy ID="rampProvServ" runat="server">
</telerik:RadAjaxManagerProxy>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbProServ" runat="server">
    <script type="text/javascript">

        function rcbProviderClassCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            var senderID = sender.get_element().id;
            var lblDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbProviderClassCode", "lblProvClasDesc")).innerHTML = lblDesc;

        }


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rgProviderClassUsage_GridCreated(sender, args) {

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

        function rgProviderClassUsage_OnCommand(sender, args) {
            if (document.getElementById("<%= hfPtyProviderClass.ClientID %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);

            }
        }


        function rcbProviderClassCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
      

    </script>
</telerik:RadScriptBlock>
<table width="1000px" runat="server">
    <tr>
        <td>
            <asp:HiddenField ID="hfPtyProviderClass" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgProviderClassUsage" runat="server" DataSourceID="edsProviderClassUsage"
                AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AutoGenerateColumns="false" Width="1000px" AllowFilteringByColumn="true">
                <ValidationSettings ValidationGroup="vgProviderClass" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgProviderClassUsage_GridCreated" OnCommand="rgProviderClassUsage_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PCU_ID" DataSourceID="edsProviderClassUsage"
                    CommandItemDisplay="Top" EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Specialty/Class" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                            CancelText="Cancel" UniqueName="EditProvCodeColumn" HeaderStyle-Width="5px">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="PROVIDER_CLASSES.PRV_CLS_CODE column"
                            AllowFiltering="true" DataField="PROVIDER_CLASSES.PRV_CLS_CODE" HeaderText="Specialty/Class"
                            UniqueName="PROVIDER_CLASSES.PRV_CLS_CODE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            SortExpression="PROVIDER_CLASSES.PRV_CLS_CODE" FilterControlWidth="70px">
                            <ItemTemplate>
                                <asp:Label ID="lblProvClassCode" runat="server" SkinID="NoBold" Text='<%# Eval("PROVIDER_CLASSES.PRV_CLS_CODE") %>'>
                                </asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbProviderClassCode" runat="server" DataSourceID="edsProviderClass"
                                    MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbProviderClassCode_OnClientSelectedIndexChanged"
                                    DropDownWidth="500px" DataValueField="PRV_CLS_ID" SelectedValue='<%# Bind("PRV_CLS_ID") %>'
                                    DataTextField="PRV_CLS_CODE" EmptyMessage="Select" HighlightTemplatedItems="true"
                                    Filter="StartsWith" AppendDataBoundItems="true" OnClientKeyPressing="rcbProviderClassCode_OnClientKeyPressing"
                                    Width="120px" TabIndex="2">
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
                                                    <asp:Label ID="lblProvClassCodeItem" runat="server" Text='<%#Eval("PRV_CLS_CODE")%>'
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
                                    ControlToValidate="rcbProviderClassCode" ErrorMessage="Please select Code" ForeColor="Red"
                                    ValidationGroup="vgProviderClass"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Description" FilterControlAltText="Filter PROVIDER_CLASSES.DESCRIPTION column"
                            DataField="PROVIDER_CLASSES.DESCRIPTION" UniqueName="PROVIDER_CLASSES.DESCRIPTION"
                            AllowFiltering="true" FilterControlWidth="150px" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" SortExpression="PROVIDER_CLASSES.DESCRIPTION">
                            <ItemTemplate>
                                <asp:Label ID="lblProvDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PROVIDER_CLASSES.DESCRIPTION") %>'
                                    TabIndex="3"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblProvClasDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="300px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="columnDeleteCode" ConfirmTextFormatString="Are you sure you want to delete the Specialty/Class - {0}?"
                            ConfirmTextFields="PROVIDER_CLASSES.PRV_CLS_CODE">
                            <HeaderStyle Width="5px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" Width="5px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsProviderClassUsage" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PROVIDER_CLASS_USAGES" Include="PROVIDER_CLASSES">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderClass" PropertyName="Value" DbType="Int32" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderClass" Name="PTY_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderClass" Name="PTY_ID" DbType="Int32"
                        PropertyName="Value" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsProviderClass" runat="server" DefaultContainerName="ClaimsProviderEntities"
                EnableFlattening="False" EntitySetName="PROVIDER_CLASSES" Select="it.[PRV_CLS_ID],it.[PRV_CLS_CODE],it.[DESCRIPTION]"
                OrderBy="it.PRV_CLS_CODE ASC">
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblProvErrMsg" runat="server" SkinID="clserror"></asp:Label>
        </td>
    </tr>
</table>
