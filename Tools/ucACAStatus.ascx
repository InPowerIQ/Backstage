<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucACAStatus.ascx.vb"
    Inherits="Tools_ucACAStatus" %>
<telerik:RadScriptBlock ID="rsbACAStatus" runat="server">
    <script language="javascript" type="text/javascript">
        var validateAcaStatus = 'Y';

        function ucACAStatus(GrpId, PtyId, WindowID) {
            document.getElementById("<%= hfPtyId.ClientID %>").value = PtyId;
            document.getElementById("<%= hfGrpId.ClientID %>").value = GrpId;
            $find(WindowID).show();
            document.getElementById("<%= btnACAStatus.ClientID %>").click();
            return false;
        }

        function rgAcaStatus_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.67) + "px";
                }
            }
        }


        function rcb_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                    sender.commitChanges();
                }
            }
        }

        function rcbRepLocation_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbRepLocation = sender.get_id();
            var senderID = sender.get_element().id;
            var lblRepLocDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbRepLocation", "lblRepLocation")).innerHTML = lblRepLocDesc;
        }

        function rcbACARptStatus_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbACARptStatus = sender.get_id();
            var senderID = sender.get_element().id;
            var lblAcaStaDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbACARptStatus", "lblACAStatDesc")).innerHTML = lblAcaStaDesc;
        }


        function rgAcaStatus_OnCommand(sender, args) {
            var rgAcaStatus = $find(sender.get_id());
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgAcaStatus")) {
                    args.set_cancel(true);
                }
                else {

                    var rcbRepLocation = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbRepLocation");
                    if (validateAcaStatus == "Y") {
                        args.set_cancel(true);
                        wsGroups.aca_report_basis(document.getElementById("<%= hfGrpId.ClientID %>").value, rcbRepLocation.get_value(), function getSuccess(result) {
                            if (result != "SUCCESS") {
                                alert(result);
                            }
                            else {
                                validateAcaStatus = "N";
                                var rgAcaStatus = $find("<%= rgAcaStatus.ClientID %>").get_masterTableView();
                                rgAcaStatus.fireCommand("PerformInsert", '');
                                validateAcaStatus = "Y";
                            }
                        }, function getFailure(result) {
                            alert(result);
                        });
                    }
                }
            }
            else if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgAcaStatus")) {
                    args.set_cancel(true);
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<div id="divEmpAcaStatus" runat="server">
    <table id="tblEmpAcaStatus" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <asp:HiddenField ID="hfPtyId" runat="server" Value="0" />
                <asp:HiddenField ID="hfGrpId" runat="server" Value="0" />
            </td>
        </tr>
        <tr>
            <td align="center" style="width: 98%">
                <telerik:RadGrid ID="rgAcaStatus" runat="server" AutoGenerateColumns="False" AllowAutomaticDeletes="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    DataSourceID="edsEmpAcaStatus" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                    Width="100%">
                    <ValidationSettings CommandsToValidate="PerformInsert, Update" EnableValidation="true"
                        ValidationGroup="vgAcaStatus" />
                    <ClientSettings>
                        <Scrolling FrozenColumnsCount="1" UseStaticHeaders="true" ScrollHeight="200px" AllowScroll="true" />
                        <ClientEvents OnGridCreated="rgAcaStatus_OnGridCreated" OnCommand="rgAcaStatus_OnCommand" />
                    </ClientSettings>
                    <MasterTableView AllowAutomaticInserts="True" DataKeyNames="EMP_ACA_REP_STA_ID,ACA_REP_STA_ID"
                        DataSourceID="edsEmpAcaStatus" EditMode="InPlace" CommandItemDisplay="Top">
                        <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add ACA Status" />
                        <CommandItemTemplate>
                            <table id="tblAltKeyCmItmTmplte" runat="server" width="100%" style="white-space: nowrap">
                                <tr>
                                    <td style="width: 1%">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add ACA Status" CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" CommandName="InitInsert" runat="server" Text="Add ACA Status"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="5%" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter ACAStaEditColumn column"
                                InsertText="Save" UpdateText="Update" UniqueName="ACAStaEditColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataType="System.String" FilterControlAltText="Filter ACA_REPORT_STATUS.STATUS_CODE column"
                                HeaderText="ACA Status" SortExpression="ACA_REPORT_STATUS.STATUS_CODE" UniqueName="AcaReportStatus">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbACARptStatus" runat="server" DataSourceID="edsAcaReportStatus"
                                        EmptyMessage="Select" Width="100px" DropDownWidth="300px" DataTextField="status_code"
                                        HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                        TabIndex="501" MarkFirstMatch="true" Filter="StartsWith" OnClientSelectedIndexChanged="rcbACARptStatus_OnClientSelectedIndexChanged"
                                        SelectedValue='<%# Bind("ACA_REP_STA_ID") %>' DataValueField="aca_rep_sta_id"
                                        ResolvedRenderMode="Classic">
                                        <HeaderTemplate>
                                            <table id="tblAcaReportHdr" runat="server" width="300px">
                                                <tr>
                                                    <td style="width: 150px">
                                                        <asp:Label ID="lblAcaStatusCodeHdr" runat="server" Text="ACA Status"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <asp:Label ID="lblAcaStatusDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table id="tblAcaReport" runat="server" width="300px">
                                                <tr>
                                                    <td style="width: 150px">
                                                        <asp:Label ID="lblAcaStatusDtl" runat="server" SkinID="NoBold" Text='<%# Eval("status_code") %>'></asp:Label>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <asp:Label ID="lblAcaStatusDescDtl" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblAcaStatusImp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAcaStatus" runat="server" ControlToValidate="rcbACARptStatus"
                                        ErrorMessage="Please select ACA Status" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAcaStatus"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblAcaStatus" runat="server" SkinID="NoBold" Text='<%# Eval("ACA_REPORT_STATUS.STATUS_CODE") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAcaStatus" runat="server" SkinID="NoBold" Text='<%# Eval("ACA_REPORT_STATUS.STATUS_CODE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="REPORTING_LOCATIONS.REP_LOC_CODE" DataType="System.String"
                                FilterControlAltText="Filter REPORTING_LOCATIONS.REP_LOC_CODE column" HeaderText="Location"
                                SortExpression="REPORTING_LOCATIONS.REP_LOC_CODE" UniqueName="REP_LOC_ID">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbRepLocation" runat="server" DataSourceID="edsReportingLocations"
                                        EmptyMessage="Select" DataTextField="REP_LOC_CODE" DataValueField="REP_LOC_ID"
                                        TabIndex="502" OnClientKeyPressing="rcb_OnClientKeyPressing" Filter="StartsWith"
                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbRepLocation_OnClientSelectedIndexChanged"
                                        DropDownWidth="250px" SelectedValue='<%# Bind("REP_LOC_ID") %>' Width="100px"
                                        ResolvedRenderMode="Classic">
                                        <HeaderTemplate>
                                            <table id="tblRepLocHdr" runat="server" width="300px">
                                                <tr>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblRepLocCodeHdr" runat="server" Text="Rep Loc Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblRepLocDes" runat="server" Text="Location"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table id="tblRepLocDtl" runat="server" width="300px">
                                                <tr>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblRepLocCodDtl" runat="server" Text='<%# Eval("REP_LOC_CODE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px">
                                                        <asp:Label ID="lblRepLocDtl" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblRepLoc" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblRepLoc" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.REP_LOC_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                UniqueName="EFFECTIVE_DATE">
                                <EditItemTemplate>
                                    <telerik:RadDatePicker ID="rdpAcaEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                        ResolvedRenderMode="Classic" Width="100px">
                                        <DateInput ID="diAcaEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="503"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrfvAcaEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpAcaEffDate"
                                        ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAcaStatus"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAcaEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                <EditItemTemplate>
                                    <telerik:RadDatePicker ID="rdpAcaTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                        ResolvedRenderMode="Classic" Width="100px">
                                        <DateInput ID="diAcaTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="504"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAcaTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter column column" HeaderText="Aca Status Desc"
                                UniqueName="column">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblACAStatDesc" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblACAStatDesc" runat="server" Text='<%# Eval("ACA_REPORT_STATUS.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblAcaStatusDes" runat="server" Text='<%# Eval("ACA_REPORT_STATUS.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter column1 column" HeaderText="Location Desc"
                                UniqueName="column1">
                                <InsertItemTemplate>
                                    <asp:Label ID="lblRepLocation" runat="server" SkinID="NoBold"></asp:Label>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lblRepLocation" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblRepLocation" runat="server" Text='<%# Eval("REPORTING_LOCATIONS.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="ACA_REPORT_STATUS.STATUS_CODE"
                                ConfirmTextFormatString="Are you sure want to delete the ACA Status - {0}?" FilterControlAltText="Filter column column"
                                UniqueName="ACAStatDeletecolumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsEmpAcaStatus" runat="server" ConnectionString="name=EnrollFlexEntities"
                    DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="EMP_ACA_REPORT_STATUS"
                    OrderBy="it.effective_date desc , it.termination_date desc" AutoGenerateWhereClause="false"
                    Where="it.GRP_ID=@GRP_ID AND it.PTY_ID=@PTY_ID" Include="ACA_REPORT_STATUS,REPORTING_LOCATIONS">
                    <InsertParameters>
                        <asp:ControlParameter Name="PTY_ID" ControlID="hfPtyId" DbType="Int32" PropertyName="Value"
                            DefaultValue="0" />
                        <asp:ControlParameter Name="GRP_ID" ControlID="hfGrpId" DbType="Int32" PropertyName="Value"
                            DefaultValue="0" />
                    </InsertParameters>
                    <WhereParameters>
                        <asp:ControlParameter Name="PTY_ID" ControlID="hfPtyId" DbType="Int32" PropertyName="Value"
                            DefaultValue="0" />
                        <asp:ControlParameter Name="GRP_ID" ControlID="hfGrpId" DbType="Int32" PropertyName="Value"
                            DefaultValue="0" />
                    </WhereParameters>
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnACAStatus" runat="server" Style="display: none;" />
            </td>
        </tr>
    </table>
</div>
<asp:EntityDataSource ID="edsAcaReportStatus" runat="server" ConnectionString="name=EnrollFlexEntities"
    DefaultContainerName="EnrollFlexEntities" EnableFlattening="False" EntitySetName="ACA_REPORT_STATUS"
    OrderBy="it.[STATUS_CODE]" Select="it.[STATUS_CODE], it.[ACA_REP_STA_ID], it.[DESCRIPTION]">
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsReportingLocations" runat="server" ConnectionString="name=EnrollFlexEntities"
    DefaultContainerName="EnrollFlexEntities" EnableFlattening="False" EntitySetName="REPORTING_LOCATIONS"
    OrderBy="it.[REP_LOC_CODE]" Select="it.[REP_LOC_ID], it.[REP_LOC_CODE], it.[DESCRIPTION]"
    Where="it.GRP_ID=@GRP_ID">
    <WhereParameters>
        <asp:ControlParameter Name="GRP_ID" ControlID="hfGrpId" DbType="Int32" PropertyName="Value"
            DefaultValue="0" />
    </WhereParameters>
</asp:EntityDataSource>
