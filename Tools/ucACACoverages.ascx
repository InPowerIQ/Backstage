<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucACACoverages.ascx.vb"
    Inherits="Tools_ucACACoverages" %>
<asp:HiddenField ID="hfACACoveragesPlanID" runat="server" />
<asp:HiddenField ID="hfACAInitEdit" runat="server" />
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbPlanACACoverage" runat="server">
    <script language="javascript" type="text/javascript">
        function rgACACoverages_OnGridCreated(sender, args) {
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
            if ($find("<%= rgACACoverages.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgACACoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }



        function rgACACoverages_OnCommand(sender, args) {
            if (args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfACACoveragesPlanID.ClientId %>").value == "") {
                    args.set_cancel(true);
                    alert("Please select a Plan or save if this is a new Plan");
                }
            }
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgACACoverages")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfACAInitEdit.ClientId  %>").value == "Yes") {
                    alert("Please save or cancel the Plan changes");
                    args.set_cancel(true);
                }
            }
        }

        function rcbACACoverages_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbACACoverages = sender.get_id();
            var senderID = sender.get_element().id;

            var lblACACoveragesDiscription = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbACACoverages", "lblInsertDescription")).innerHTML = lblACACoveragesDiscription;
        }

        function imgAddACACoverage_onClientClick(sender) {
            if (document.getElementById("<%= hfACACoveragesPlanID.ClientId  %>").value == "") {
                alert("Please select a Plan or save if this is a new Plan");
                return false;
            }
            else if (document.getElementById("<%= hfACAInitEdit.ClientId  %>").value == "Yes") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
        }

        function rcbACACoverages_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }

        }

                         
    </script>
</telerik:RadScriptBlock>
<table id="tblACACoverage" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgACACoverages" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsACACoverages"
                AllowSorting="True" Width="100%">
                <ValidationSettings ValidationGroup="vgACACoverages"></ValidationSettings>
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgACACoverages_OnGridCreated" OnCommand="rgACACoverages_OnCommand" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_ACA_COV_ID" DataSourceID="edsACACoverages"
                    EditMode="InPlace" CommandItemDisplay="Top">
                    <RowIndicatorColumn FilterControlAltText="Filter RowIndicator coloum" Visible="true">
                    </RowIndicatorColumn>
                    <CommandItemSettings AddNewRecordText="Add ACA Coverage" ShowAddNewRecordButton="true" />
                    <CommandItemTemplate>
                        <table id="tb1ACACoveragesTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add ACA Coverage" OnClientClick="return imgAddACACoverage_onClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddACACoverage_onClientClick(this);"
                                        CommandName="InitInsert" Text="Add ACA Coverage"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkACACoverageClearFilter" runat="server" Text="Clear Filter"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkACACoverageShowFilt" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            CancelText="Cancel" UniqueName="ACACoveragesEdit">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="ACA_COVERAGES.ACA_CVG_TYP_CODE" FilterControlAltText="Filter ACA_COVERAGES.ACA_CVG_TYP_CODE column"
                            HeaderText="ACA Coverage" SortExpression="ACA_COVERAGES.ACA_CVG_TYP_CODE" UniqueName="ACA_COVERAGES.ACA_CVG_TYP_CODE"
                            AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="40%">
                            <ItemTemplate>
                                <asp:Label ID="lblACACoverage" runat="server" Text='<%# Eval("ACA_COVERAGES.ACA_CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbACACoverages" runat="server" SelectedValue='<%# Bind("ACA_COV_ID") %>'
                                    TabIndex="1" OnClientSelectedIndexChanged="rcbACACoverages_OnClientSelectedIndexChanged"
                                    DropDownWidth="550px" DataSourceID="edsACACove" DataTextField="ACA_CVG_TYP_CODE"
                                    DataValueField="ACA_COV_ID" EmptyMessage="Select" Width="80%" HighlightTemplatedItems="true"
                                    OnClientKeyPressing="rcbACACoverages_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                    MarkFirstMatch="true" Filter="StartsWith">
                                    <HeaderTemplate>
                                        <table width="550px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblACACov" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblACACoverage" runat="server" Text="Comments"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 50px;">
                                                    <asp:Label ID="lblACAExludeFlg" runat="server" Text="Exclude?"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblACACoveragesCode" runat="server" SkinID="NoBold" Text='<%# Eval("ACA_CVG_TYP_CODE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 350px;">
                                                    <asp:Label ID="lblACACoveragesDiscription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 50px;">
                                                    <asp:Label ID="lblACACvgExclFlg" runat="server" SkinID="NoBold" Text='<%# Eval("EXCLUDE_REPORT_FLAG") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblACACoverages" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvACACoverages" runat="server" ControlToValidate="rcbACACoverages"
                                    Display="Dynamic" ErrorMessage="Please select ACA Coverage" ValidationGroup="vgACACoverages"
                                    InitialValue="" ForeColor="Red"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblACACoverage" runat="server" Text='<%#Eval("ACA_COVERAGES.ACA_CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                Width="19%" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="19%" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlAltText="Filter EFFECTIVE_DATE column"
                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                            FilterControlWidth="60%" AllowFiltering="true">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpACACovEffdate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                    AutoPostBack="false" MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy"
                                    DateInput-TabIndex="2" Width="70%">
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffeDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCarEffDate" runat="server" ControlToValidate="rdpACACovEffdate"
                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgACACoverages"
                                    Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEFFECTIVE_DATE" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" SortExpression="TERMINATION_DATE"
                            UniqueName="TERMINATION_DATE" FilterControlWidth="60%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpACACovTerminationdate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                    AutoPostBack="false" MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="70%">
                                    <DateInput ID="diTermdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <br />
                                <asp:CompareValidator ID="cvACATermDate" runat="server" ControlToCompare="rdpACACovEffdate"
                                    ErrorMessage="Term date must be <br/> greater than effective <br/> date" Display="Dynamic"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpACACovTerminationdate" ForeColor="Red"
                                    ValidationGroup="vgACACoverages" Type="Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="TERMINATION_DATE" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACA_COVERAGES.DESCRIPTION" FilterControlAltText="Filter ACA_COVERAGES.DESCRIPTION column"
                            HeaderText="Description" SortExpression="ACA_COVERAGES.DESCRIPTION" UniqueName="ACA_COVERAGES.DESCRIPTION"
                            FilterControlWidth="90%" AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsertDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditDescription" runat="server" Text='<%#Eval("ACA_COVERAGES.DESCRIPTION") %>'
                                    TabIndex="4" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("ACA_COVERAGES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40%"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="DeleteACACoverages" ConfirmTextFormatString="Are you sure you want to delete this ACACoverage - {0}?"
                            ConfirmTextFields="ACA_COVERAGES.ACA_CVG_TYP_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsACACoverages" runat="server" DefaultContainerName="SetupPlansACAModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PLAN_ACA_COVERAGES" Include="ACA_COVERAGES" OrderBy="it.ACA_COVERAGES.ACA_CVG_TYP_CODE">
                <WhereParameters>
                    <asp:ControlParameter Name="PLN_ID" ControlID="hfACACoveragesPlanID" PropertyName="Value"
                        DbType="Int32" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter Name="PLN_ID" ControlID="hfACACoveragesPlanID" PropertyName="Value"
                        DbType="Int32" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsACACove" runat="server" DefaultContainerName="SetupPlansACAModel"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="ACA_COVERAGES" Where="it.DISPLAY_FLAG='Y'" OrderBy="it.ACA_CVG_TYP_CODE">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <asp:Label ID="lblACACoveragesErrMsg" runat="server"></asp:Label>
        </td>
    </tr>
</table>
