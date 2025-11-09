<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucProviderAffiliations.ascx.vb"
    Inherits="Tools_ucProviderAffiliations" %>
<%@ Register Src="~/Tools/ucPartyTypeSearch.ascx" TagName="ucPartyTypeSearch" TagPrefix="UC" %>
<telerik:RadAjaxManagerProxy ID="rmpProvAffiliations" runat="server">
</telerik:RadAjaxManagerProxy>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbProvAffiliations" runat="server">
    <script type="text/javascript">

        function rgProviderAffiliations_GridCreated(sender, args) {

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

        function find_OnClientClicked(sender) {
            document.getElementById("<%= hfControlId.ClientID %>").value = sender.id;
            ucPartyTypeSearch("ucProviderAffiliations");
            return false;
        }


        function ReturnSelectedPtyAffiliation(PtyID, SSN, NAME) {
            document.getElementById("<%= hfProvAff.ClientID %>").value = PtyID;
            var hfControlId = document.getElementById("<%= hfControlId.ClientID %>").value
            var rtbssnAff = hfControlId.replace("FindButton", "rtbssnAff");
            var lblNameNonedit = hfControlId.replace("FindButton", "lblNameNonedit");
            var lblPtyNonEdit = hfControlId.replace("FindButton", "lblPtyNonEdit");
            $find(rtbssnAff).set_value(SSN);
            document.getElementById(lblNameNonedit).innerHTML = NAME;
            document.getElementById(lblPtyNonEdit).innerHTML = PtyID;
        }


        function rgProviderAffiliations_OnCommand(sender, args) {
            if (document.getElementById("<%= hfPtyProviderAffiliations.ClientID %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);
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
            <asp:HiddenField ID="hfPtyProviderAffiliations" runat="server" />
            <asp:HiddenField ID="hfProvAff" runat="server" />
            <asp:HiddenField ID="hfControlId" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgProviderAffiliations" runat="server" DataSourceID="edsProviderAffiliations"
                AllowFilteringByColumn="true">
                <ValidationSettings  ValidationGroup="vgProvAffiliation" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgProviderAffiliations_GridCreated" OnCommand="rgProviderAffiliations_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRO_HOS_ID" DataSourceID="edsProviderAffiliations"
                    AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                    CommandItemDisplay="Top" EditMode="InPlace">
                    <CommandItemSettings AddNewRecordText="Add Affiliation" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                            CancelText="Cancel" UniqueName="EditProvAffColumn" HeaderStyle-Width="5px">
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.FID_SSN" HeaderText="TIN" AutoPostBackOnFilter="true"
                            AllowFiltering="true" FilterControlAltText="PARTIES.FID_SSN column" CurrentFilterFunction="StartsWith">
                            <EditItemTemplate>
                                <asp:ImageButton ID="FindButton" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Provider" OnClientClick="return find_OnClientClicked(this);" />
                                <telerik:RadTextBox ID="rtbssnAff" runat="server" Width="100px" MaxLength="12" Text='<%# Eval("PARTIES.FID_SSN") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:ImageButton ID="FindButton" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Provider" OnClientClick="return find_OnClientClicked(this);" />
                                <telerik:RadTextBox ID="rtbssnAff" runat="server" Width="100px" MaxLength="12"  ClientEvents-OnKeyPress="RestrictEnterKey" >
                                </telerik:RadTextBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbldispPtyNum" runat="server" Text='<%# Eval("PARTIES.FID_SSN") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle Width="70px" VerticalAlign="Top" HorizontalAlign="Left" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Name" DataField="PARTIES.NAME" UniqueName="NAME"
                            FilterControlWidth="150px" AutoPostBackOnFilter="true" FilterControlAltText="PARTIES.NAME column">
                            <EditItemTemplate>
                                <asp:Label ID="lblNameNonedit" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.NAME") %>'></asp:Label>
                                <asp:HiddenField ID="hfname" runat="server" Value='<%# Eval("PARTIES.NAME") %>' />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblNameNonedit" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblNameedit" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.NAME") %>'
                                    TabIndex="3"></asp:Label>
                                <asp:HiddenField ID="hfname" runat="server" Value='<%# Eval("PARTIES.NAME") %>' />
                            </ItemTemplate>
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Pty ID" DataField="PARTIES.PTY_NUM" FilterControlWidth="150px"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="PARTIES.PTY_NUM column">
                            <InsertItemTemplate>
                                <asp:Label ID="lblPtyNonEdit" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_ID_HOSPITAL") %>' ></asp:Label></InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPty" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_ID_HOSPITAL") %>'
                                    TabIndex="3"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate> 
                                <asp:Label ID="lblPtyNonEdit" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_ID_HOSPITAL") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="50px" />
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Effective Date"
                            SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpProvEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                     <DateInput ID="DateInput1" runat="server" >
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManProvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvProvEffDate" runat="server" ControlToValidate="rdpProvEffDate"
                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgProvAffiliation"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbldispEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="25px"
                                Wrap="false" />
                            <ItemStyle Width="25px" VerticalAlign="Top" HorizontalAlign="Center" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Termination Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpProvTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                     <DateInput ID="DateInput1" runat="server" >
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpProvEffDate"
                                    ErrorMessage="</br>Term date must be greater than effective date</br>" Display="Dynamic"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpProvTermDate" ForeColor="Red"
                                    ValidationGroup="vgProvAffiliation" Type="Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbldispTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="25px"
                                Wrap="false" />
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
        </td>
    </tr>
    <tr>
        <td>
            <asp:EntityDataSource ID="edsProviderAffiliations" runat="server" 
                DefaultContainerName="ClaimsProviderEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PROV_HOSP_AFFILIATIONS"
                Include="PARTIES,PARTIES1">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAffiliations" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAffiliations" Name="PTY_ID_PROVIDER"
                        DbType="Int32" PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfProvAff" Name="PTY_ID_HOSPITAL" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="hfPtyProviderAffiliations" Name="PTY_ID_PROVIDER"
                        DbType="Int32" PropertyName="Value" />
                    <asp:ControlParameter ControlID="hfProvAff" Name="PTY_ID_HOSPITAL" DbType="Int32"
                        PropertyName="Value" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
