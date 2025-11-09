<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPortalLinks.ascx.vb"
    Inherits="Tools_ucPortalLinks" %>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbPortalLinks" runat="server">
    <script type="text/javascript">


        function rgGrpPortalLink_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = 75 + "px";
            }

            if ($find("<%= rgGrpPortalLink.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgGrpPortalLink.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgGrpPortalLink_OnCommand(sender, args) {
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgportalLinks")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgportalLinks")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelUpdate") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfPortalLinkEdit.ClientId %>").value == "Yes") {
                    alert("Please save or cancel the Group changes");
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%= hfPtlLkRepLocChanges.ClientId %>").value == "Yes") {
                    alert("Please save or cancel the Reporting Location changes");
                    args.set_cancel(true);
                }
            }
        }

        function imgAddRecordPort_OnClientClick(sender) {
            if (document.getElementById("<%= hfGrpPrtlLinksId.ClientId %>").value == "") {
                alert("Please select a Group or save if this is a new Group");
                return false;
            }
            else if (document.getElementById("<%= hfPortalLinkEdit.ClientId %>").value == "Yes") {
                alert("Please save or cancel the Group changes");
                return false;
            }
            else if (document.getElementById("<%= hfPtlLkRepLocChanges.ClientId %>").value == "Yes") {
                alert("Please save or cancel the Reporting Location changes");
                return false;
            }
        }


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

       
    </script>
</telerik:RadScriptBlock>
<table id="tblPortalLinks" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfGrpPrtlLinksId" runat="server" />
            <asp:HiddenField ID="hfPortalLinkEdit" runat="server" />
            <asp:HiddenField ID="hfPtlLkRepLocChanges" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgGrpPortalLink" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsGrpPortalLinks"
                Width="100%" AllowFilteringByColumn="false" AllowSorting="true">
                <ValidationSettings ValidationGroup="vgportalLinks" />
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgGrpPortalLink_GridCreated" OnCommand="rgGrpPortalLink_OnCommand" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PORT_OTHER_LINK_ID"
                    AllowMultiColumnSorting="true" DataSourceID="edsGrpPortalLinks" EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Portal Link" />
                    <RowIndicatorColumn FilterControlAltText="Filter RowIndicator column" Visible="False">
                    </RowIndicatorColumn>
                    <ExpandCollapseColumn FilterControlAltText="Filter ExpandColumn column" Visible="True"
                        Created="True">
                    </ExpandCollapseColumn>
                    <CommandItemTemplate>
                        <table id="tblPortLnkCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Portal Link" OnClientClick=" return imgAddRecordPort_OnClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecordPort_OnClientClick(this);"
                                        CommandName="InitInsert" Text="Add Portal Link" SkinID="NoBold"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkPrtClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkPortLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            CancelText="Cancel" UniqueName="GrpPortalEditCmdColumn" HeaderStyle-Width="50px">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="WEBSITE" FilterControlAltText="Filter WEBSITE column"
                            HeaderText="Link" SortExpression="WEBSITE" UniqueName="WEBSITE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="95%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbWebsite" runat="server" Text='<%# Bind("WEBSITE") %>'
                                    Wrap="false" MaxLength="2000" Width="40%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblWebsite" runat="server" Text="*" SkinID="clserror">
                                </asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvWebsite" runat="server" ControlToValidate="rtbWebsite"
                                    Display="Dynamic" ErrorMessage="Please enter Link" ForeColor="Red" ValidationGroup="vgportalLinks"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWebsite" runat="server" Text='<%# Eval("WEBSITE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="95%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                    Width="40%" MaxLength="500" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDescription" runat="server" Text="*" SkinID="clserror">
                                </asp:Label>
                                <br>
                                <asp:RequiredFieldValidator ID="rfvPortalLnkDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgportalLinks"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter GridPortLnkDelClmn column"
                            UniqueName="GridPortLnkDelClmn" ConfirmTextFormatString="Are you sure you want to delete this Portal Link - {0}?"
                            ConfirmTextFields="WEBSITE">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsGrpPortalLinks" runat="server" ConnectionString="name=SetGroupsEntities"
                DefaultContainerName="SetGroupsEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PORTAL_OTHER_LINKS">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfGrpPrtlLinksId" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfGrpPrtlLinksId" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
