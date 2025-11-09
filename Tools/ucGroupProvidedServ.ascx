<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupProvidedServ.ascx.vb"
    Inherits="Tools_ucGroupProvidedServ" %>
<telerik:RadScriptBlock ID="rsbProServ" runat="server">
    <script type="text/javascript">
        var OldAdmServID = ""
        var AdmServOpenFlag = "N"
        var ServId = ""
        var ProvidServClear = "Y"
        function rcbAdminServices_OnClientSelectedIndexChanged(sender, eventArgs) {

            if (sender.get_text() != "") {
                var Desc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(sender.get_id().replace("ADMIN_SERVICES.ADM_SERV_CODE_Insert_rcbAdminServices", "ADMIN_SERVICES.DESCRIPTION_Insert_lblInsAdmServ")).innerHTML = Desc;
                AdmServOpenFlag = "N"
            }
        }

        function rcbAdminServices_OnClientKeyPressing(sender, args) {

            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());

                }
            }
        }

        function rcbEditAdminServices_OnClientDropDownOpened(sender, args) {
            AdmServOpenFlag = "Y"
        }

        function ProviderServInsert_Click(sender, args) {
            var ProvServgrid = $find("<%= rgGrpProvService.ClientID %>");
            ProvidServClear = "N"


            if (document.getElementById("<%= hfGrpProvSevId.ClientId %>").value == "") {
                alert("Please select a Group or save if this is a new Group");

            }
            else if (document.getElementById("<%= hfGrpProvSerIntEdit.ClientId %>").value == "Yes") {
                alert("Please save or cancel the Group Changes");

            }
            else if (document.getElementById("<%= hfGrpProvRepLocChanges.ClientId %>").value == "Yes") {
                alert("Please save or cancel the Reporting Location changes");

            }
            else {
                ProvServgrid.get_masterTableView().fireCommand("InitInsert", "");
            }
            return false;
        }


        function rgGrpProvService_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (130 > dataHeight) {
                scrollArea.style.height = dataHeight + 20 + "px";
            }
            else {
                scrollArea.style.height = (160 * 0.67) + "px";
            }
            if ($find("<%= rgGrpProvService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }

        }


        function ibCancelChanges_OnClientClick(sender) {
            var ProvServgrid = $find("<%= rgGrpProvService.ClientID %>");
            ProvServgrid.get_batchEditingManager().cancelChanges(ProvServgrid.get_masterTableView());
            return false;
        }

        function ibSaveChanges_OnClientClick(sender) {
            var ProvServgrid = $find("<%= rgGrpProvService.ClientID %>");
            ProvServgrid.get_batchEditingManager().saveChanges(ProvServgrid.get_masterTableView());
            return false;
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }



        function rgGrpProvService_OnBatchEditOpened(sender, args) {
            rgGrpProvService_GridCreated(sender, '')

            if (args.get_columnUniqueName() === "ADMIN_SERVICES.ADM_SERV_CODE") {
                var PlnCell = args.get_cell();
                var PlnEnrTrm = $telerik.findControl(PlnCell, "rcbAdminServices")

                if (PlnEnrTrm != null) {
                    if (ProvidServClear == "N") {
                        PlnEnrTrm.clearSelection();
                        ProvidServClear = "Y"
                    }


                }

            }

            if (args.get_row().id.indexOf("-") != -1) {
                for (var NwItmIndx = 0; NwItmIndx < $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().get_dataItems().length; NwItmIndx++) {
                    var Nwdatarow = $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().get_dataItems()[NwItmIndx];
                    if (Nwdatarow.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().getCellByColumnUniqueName(Nwdatarow, "GrpProvServDelClmn").style.visibility = "hidden";
                    else
                        break;
                }
            }

        }

        function rgGrpProvService_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var NwItmIndx = 0; NwItmIndx < $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().get_dataItems().length; NwItmIndx++) {
                    var Nwdatarow = $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().get_dataItems()[NwItmIndx];
                    if (Nwdatarow.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgGrpProvService.ClientID%>').get_masterTableView().getCellByColumnUniqueName(Nwdatarow, "GrpProvServDelClmn").style.visibility = "";
                    else
                        break;
                }
            }


        }
        function lnkRptClearFilter_OnClientClick(sender) {
            var ProvServgrid = $find("<%= rgGrpProvService.ClientID %>");
            var ProvServChanges = ProvServgrid.get_batchEditingManager().hasChanges(ProvServgrid.get_masterTableView());
            if (ProvServChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }

        }
        function rgGrpProvService_OnCommand(sender, args) {

            var ProvServChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (ProvServChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }

        function RebindGridButton_onClientClick(sender) {
            var ProvServgrid = $find("<%= rgGrpProvService.ClientID %>");
            var ProvServChanges = ProvServgrid.get_batchEditingManager().hasChanges(ProvServgrid.get_masterTableView());
            if (ProvServChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblProvServices" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfGrpProvSevId" runat="server" />
            <asp:HiddenField ID="hfGrpProvSerIntEdit" runat="server" />
            <asp:HiddenField ID="hfGrpProvRepLocChanges" runat="server" />
            <asp:HiddenField ID="hfShowFilter" runat="server" Value="Yes" />
            <asp:HiddenField ID="hfRefreshButton" runat="server" Value="No" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgGrpProvService" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsGrpProvService"
                GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowFilteringByColumn="false"
                AllowSorting="true">
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgGrpProvService_GridCreated" OnBatchEditOpened="rgGrpProvService_OnBatchEditOpened"
                        OnBatchEditClosed="rgGrpProvService_OnBatchEditClosed" OnCommand="rgGrpProvService_OnCommand" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgGrpProvservice" />
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_ADM_SERV_ID" CommandItemDisplay="Top"
                    EditMode="Batch" AllowMultiColumnSorting="true" AllowAutomaticDeletes="true"
                    BatchEditingSettings-OpenEditingEvent="Click" BatchEditingSettings-EditType="Row"
                    AllowAutomaticInserts="true" AllowAutomaticUpdates="true" DataSourceID="edsGrpProvService">
                    <CommandItemSettings AddNewRecordText="Add Provided Service" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return ProviderServInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Provided Service"
                                        OnClientClick="return ProviderServInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 70px; white-space: nowrap;" align="right">
                                    <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkRptClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px; white-space: nowrap;">
                                    <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkRptClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="2%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="ADMIN_SERVICES.ADM_SERV_CODE" FilterControlAltText="Filter ADMIN_SERVICES.ADM_SERV_CODE column"
                            HeaderText="Service" UniqueName="ADMIN_SERVICES.ADM_SERV_CODE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" SortExpression="ADMIN_SERVICES.ADM_SERV_CODE"
                            FilterControlWidth="80%">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbAdminServices" runat="server" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbAdminServices_OnClientSelectedIndexChanged"
                                    DropDownWidth="550px" EmptyMessage="Select" HighlightTemplatedItems="true" Width="140px"
                                    OnClientKeyPressing="rcbAdminServices_OnClientKeyPressing" Filter="StartsWith"
                                    DataSourceID="sdsAdminServ" DataTextField="adm_serv_code" DataValueField="adm_serv_id"
                                    TabIndex="1">
                                    <HeaderTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblAdmServCodeHdr" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 350px;">
                                                    <asp:Label ID="lblAdmServDescHdr" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblAdmServCode" runat="server" SkinID="NoBold" Text='<%# Eval("ADM_SERV_CODE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 350px;">
                                                    <asp:Label ID="lblAdmServDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'>
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblAdmServCode" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAdmServCode" runat="server" Display="Dynamic"
                                    ControlToValidate="rcbAdminServices" ErrorMessage="Please select Service" ForeColor="Red"
                                    ValidationGroup="vgGrpProvservice"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditServCode" runat="server" SkinID="NoBold" Text='<%# Eval("ADMIN_SERVICES.ADM_SERV_CODE") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAdmServCode" runat="server" SkinID="NoBold" Text='<%# Eval("ADMIN_SERVICES.ADM_SERV_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="190px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Service Description" FilterControlAltText="Filter ADMIN_SERVICES.DESCRIPTION column"
                            DataField="ADMIN_SERVICES.DESCRIPTION" UniqueName="ADMIN_SERVICES.DESCRIPTION"
                            FilterControlWidth="88%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            SortExpression="ADMIN_SERVICES.DESCRIPTION">
                            <ItemTemplate>
                                <asp:Label ID="lblAdmServDes" runat="server" SkinID="NoBold" Text='<%# Eval("ADMIN_SERVICES.DESCRIPTION") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditAdmServ" runat="server" SkinID="NoBold" Text='<%# Eval("ADMIN_SERVICES.DESCRIPTION") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsAdmServ" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="75%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpServEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                    Width="100px" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput ID="diSerEffDate" runat="server" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvServEffDate" runat="server" ControlToValidate="rdpServEffDate"
                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgGrpProvservice"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="150px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="75%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpServTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                    Width="100px" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput ID="diServTerm" runat="server" TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTerminationDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                            HeaderText="Comments" SortExpression="MEMO" UniqueName="MEMO" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="90%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbServiceMemo" runat="server" Text='<%# Bind("MEMO") %>'
                                    Width="300px" MaxLength="80" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="GrpProvServDelClmn">
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsGrpProvService" runat="server" ConnectionString="name=SetGroupsEntities"
                DefaultContainerName="SetGroupsEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="GROUP_ADMIN_SERVICES"
                Include="ADMIN_SERVICES" OrderBy="it.TERMINATION_DATE Desc,it.ADMIN_SERVICES.ADM_SERV_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfGrpProvSevId" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfGrpProvSevId" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsAdminServ" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand=" SELECT 
                                 Ass.adm_serv_id 
                                 ,Ass.adm_serv_code 
                                 ,Ass.description 
                           FROM 
                                 Admin_services ass 
                           WHERE 
                                 NOT EXISTS(SELECT 1 FROM group_admin_services gas WHERE gas.adm_serv_id = Ass.adm_serv_id AND gas.grp_id = :GRP_ID)
                ORDER BY Ass.adm_serv_code">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfGrpProvSevId" PropertyName="Value" DbType="Int32"
                        Name="GRP_ID" />
                </SelectParameters>
            </asp:SqlDataSource>
            <telerik:RadListBox ID="rlbServices" runat="server" Style="display: none">
            </telerik:RadListBox>
        </td>
    </tr>
</table>
