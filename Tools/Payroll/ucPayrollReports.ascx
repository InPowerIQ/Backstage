<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollReports.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollReports" %>
<asp:HiddenField ID="hfPayInfoIdReports" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">
        var browserWinHeight;
        function rgReports_OnGridCreated(sender, args) {
            var browserWinHeight;
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;

            }

            var provdecidedHt = (browserWinHeight - 320);
            var scrollArea = $find("<%= rgReports.ClientID %>").GridDataDiv;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgReports.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgReports.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgReports.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgReports.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgReports.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgReports.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgReports.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rcbReports_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbReports", "lblInsPortDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblPortDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbReports", "lblITPortalDisplayOrder")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblPortDisplaySeq").innerHTML;
            }
        }

        function rcbReports_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbReports", "lblInsPortDescription")).innerHTML = "";
                document.getElementById(sender.get_id().replace("rcbReports", "lblITPortalDisplayOrder")).innerHTML = "";
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdReports.ClientID %>").value == "") {
                alert("Please select a Group");
                return false;
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }         
    </script>
</telerik:RadScriptBlock>
<table width="100%" id="tblReports" runat="server" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgReports" runat="server" DataSourceID="edsClientPayollReports"
                CellSpacing="0" GridLines="None" Width="80%" AllowAutomaticDeletes="True" AllowSorting="true"
                AllowFilteringByColumn="false" AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgReports_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLI_PAY_REP_ID,CLIENT_PAY_INFO_ID "
                    DataSourceID="edsClientPayollReports" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Report" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        CommandName="InitInsert" ToolTip="Add Report" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Report" ForeColor="White"
                                        ToolTip="Add Report" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditReport" InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE"
                            FilterControlAltText="Filter PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE  column"
                            HeaderText="Report" SortExpression="PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE"
                            UniqueName="PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbReports" runat="server" DataTextField="PORT_ATT_TYP_CODE"
                                    AllowCustomText="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    SelectedValue='<%# Bind("PORT_ATT_TYP_ID") %>' OnClientDropDownClosed="rcbReports_OnClientDropDownClosed"
                                    DataValueField="PORT_ATT_TYP_ID" OnClientSelectedIndexChanged="rcbReports_OnClientSelectedIndexChanged"
                                    Width="70%" DataSourceID="edsPortalAttachmentTypes" DropDownWidth="500px" EmptyMessage="Select"
                                    TabIndex="1">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrPortAttTypCode" runat="server" Text="Report"></asp:Label>
                                                </td>
                                                <td style="width: 300px;" align="left">
                                                    <asp:Label ID="lblHdrPortDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrPortDisplaySeq" runat="server" Text="Seq" Style="display: none;"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblPortAttTypCode" runat="server" SkinID="NoBold" Text='<%# Eval("PORT_ATT_TYP_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblPortDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblPortDisplaySeq" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvReports" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvReports" runat="server" ControlToValidate="rcbReports"
                                    Display="Dynamic" ErrorMessage="Please select a Report" ForeColor="Red"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblReports" runat="server" Text='<%# Eval("PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PORTAL_ATTACHMENT_TYPES.DESCRIPTION" FilterControlAltText="Filter PORTAL_ATTACHMENT_TYPES.DESCRIPTION column"
                            HeaderText="Description" SortExpression="PORTAL_ATTACHMENT_TYPES.DESCRIPTION"
                            UniqueName="PORTAL_ATTACHMENT_TYPES.DESCRIPTION" FilterControlWidth="70%" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith">
                            <ItemTemplate>
                                <asp:Label ID="lblPortDescription" runat="server" Text='<%# Eval("PORTAL_ATTACHMENT_TYPES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsPortDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER" DataType="System.Int16"
                            FilterControlAltText="Filter PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER column" HeaderText="Seq"
                            SortExpression="PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER" UniqueName="PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <InsertItemTemplate>
                                <asp:Label ID="lblITPortalDisplayOrder" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPortalDisplayOrder" runat="server" Text='<%# Eval("PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Report - {0}?"
                            ConfirmTextFields="PORTAL_ATTACHMENT_TYPES.PORT_ATT_TYP_CODE" FilterControlAltText="Filter column column"
                            UniqueName="DeleteReport">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientPayollReports" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_PAYROLL_REPORTS" Include="PORTAL_ATTACHMENT_TYPES" OrderBy="it.PORTAL_ATTACHMENT_TYPES.DISPLAY_ORDER">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdReports" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsPortalAttachmentTypes" runat="server" DefaultContainerName="PayBillEarnSetEntities"
                EnableFlattening="False" EntitySetName="PORTAL_ATTACHMENT_TYPES" OrderBy="it.DISPLAY_ORDER" Where=" it.module_name = 'PAYROLL' AND NOT EXISTS ( SELECT 1 FROM client_payroll_reports AS cpr WHERE cpr.port_att_typ_id = it.port_att_typ_id  AND cpr.client_pay_info_id = @P_CLIENT_PAY_INFO_ID ) ">
                  <WhereParameters>
                            <asp:ControlParameter ControlID="hfPayInfoIdReports" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32" PropertyName="Value" />
                  </WhereParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<table width="80%">
    <tr>
        <td width="80%" align="right">
            <telerik:RadButton ID="rbCopyReport" runat="server" Text="Copy Reports">
            </telerik:RadButton>
        </td>
    </tr>
</table>
