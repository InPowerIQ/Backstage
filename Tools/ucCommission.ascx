<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCommission.ascx.vb"
    Inherits="Tools_ucCommission" %>
<%@ Register Src="~/Tools/ucPartyForGrid.ascx" TagName="ucPartyForGrid" TagPrefix="UC" %>
<asp:HiddenField ID="hfSelContractID" runat="server" />
<asp:HiddenField ID="hfContractMode" runat="server" />
<asp:HiddenField ID="hfCommHealthCenterId" runat="server" />
<asp:HiddenField ID="hfCommKey" runat="server" />
<telerik:RadScriptBlock ID="rsbCommission" runat="server">
    <script type="text/javascript" language="javascript">
        var CurrentDate = "";

        // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        CurrentDate = retDate ;
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });   // Added by Vignesh Babu.S.S on 11-02-2016  


        function rgCommission_OnCommand(sender, args) {

            if (args.get_commandName() == "InitInsert" || args.get_commandName() == "Edit") {

                if (document.getElementById("<%= hfContractMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Contract");
                    args.set_cancel(true);
                }

            }



            if (document.getElementById("<%= hfSelContractID.ClientID %>").value == "") {
                alert("Please select a Contract");
                args.set_cancel(true);

            }

            if (document.getElementById("<%= hfCommHealthCenterId.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                args.set_cancel(true);
            }



            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgCommission")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function ibFindParty_OnClientClick(sender, args) {
            ucPartySearch();
            return false;
        }


        //Validation for Termdate when Edit

        
        function cvEditTermdate_ClientValidationFunction(sender, args) {            
            var rdpTermDate = $find(sender.controltovalidate);
            var fromdate = new Date(document.getElementById(sender.id.replace("cvEditTermDate", "lblEEffdate")).innerHTML.split('-').join('/'));


            if (rdpTermDate.get_selectedDate() != null) {

                var FormatConTermdate = document.getElementById("<%=hfContractTermDate.ClientID %>").value;
                var FormatConEffdate = document.getElementById("<%=hfContractEffDate.ClientID %>").value;

                var ContractTermdate = new Date(FormatConTermdate.split('-').join('/'));
               
                var ContractEffdate = new Date(FormatConEffdate.split('-').join('/'));
                var Termdate = $find(sender.controltovalidate).get_selectedDate();


                if (ContractTermdate < Termdate || Termdate < ContractEffdate) {
                    alert("Termination date  should be within the period  " + FormatConEffdate + " to " + FormatConTermdate);
                    args.IsValid = false;
                }

                else if (fromdate > rdpTermDate.get_selectedDate()) {

                    alert("Termination Date on or after the Effective Date");
                    args.IsValid = false;
                }

                // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
                else if (rdpTermDate.get_selectedDate() < new Date(CurrentDate.format("MM/dd/yyyy"))) {
                    alert("Termination Date should be  today or future");
                    args.IsValid = false;
                }


            }
        }



        // Validation for Termdate when Insert

        function cvInsertTermDate_ClientValidationFunction(sender, args) {            
            var rdpTermDate = $find(sender.controltovalidate);
            var rdpfromdate = $find(sender.id.replace("cvInsTermDate", "rdpEffdate")).get_selectedDate();

            if (rdpTermDate.get_selectedDate() != null) {

                var FormatConTermdate = document.getElementById("<%=hfContractTermDate.ClientID %>").value;
                var FormatConEffdate = document.getElementById("<%=hfContractEffDate.ClientID %>").value;

                var ContractTermdate = new Date(FormatConTermdate.split('-').join('/'));

                var ContractEffdate = new Date(FormatConEffdate.split('-').join('/'));
                var Termdate = $find(sender.controltovalidate).get_selectedDate();


                if (ContractTermdate < Termdate || Termdate < ContractEffdate) {
                    if (rdpfromdate <= rdpTermDate.get_selectedDate()) {
                        alert("Termination date  should be within the period  " + FormatConEffdate + " to " + FormatConTermdate);
                        args.IsValid = false;
                    }
                }


                else {
                    if (rdpfromdate <= rdpTermDate.get_selectedDate()) {
                        // Added by Vignesh Babu.S.S on 11-02-2016 To Get Server Current Date
                        if (rdpTermDate.get_selectedDate() < new Date(CurrentDate.format("MM/dd/yyyy"))) {
                            alert("Termination Date should be  today or future");
                            args.IsValid = false;
                        }
                    }
                }

            }
        }

        function rcbPartySearch_OnClientLoad(sender, args) {
            sender.requestItems();
        }

        function cvPartyForGrid_ClientValidationFunction(sender, args) {
            var rcbParty = $find(sender.id.replace("cvPartyForGrid", "ucPartyForGrid_rcbPartySearch"));
            if (rcbParty.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function ValidateEffDate(sender, args) {
            var FormatConEffdate = document.getElementById("<%=hfContractEffDate.ClientID %>").value;
            var FormatConTermdate = document.getElementById("<%=hfContractTermDate.ClientID %>").value;
            var ContractEffdate = new Date(FormatConEffdate.split('-').join('/'));
            var ContractTermdate = new Date(FormatConTermdate.split('-').join('/'));
            var Effdate = $find(sender.controltovalidate).get_selectedDate();

            if (ContractEffdate > Effdate || Effdate > ContractTermdate) {
                alert("Effective date  should be within the  period " + FormatConEffdate + " to " + FormatConTermdate);
                args.IsValid = false;
            }
        }

        // space near < symbol
        function Memo_Blur(sender, args) {
            var rtbNotes = sender;
            rtbNotes.set_value(rtbNotes.get_value().replace(/\< /g, '<'));
            rtbNotes.set_value(rtbNotes.get_value().replace(/\</g, '< '));
        }
        function rcbGLAccount_OnClientKeyPressing(sender, args) {

            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());


                }
            }
        }         

    </script>
</telerik:RadScriptBlock>
<table id="tblCommission" width="100%" runat="server" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgCommission" runat="server" DataSourceID="edsCommission" GroupPanelPosition="Top"
                AllowSorting="true" Width="100%" ResolvedRenderMode="Classic" AutoGenerateColumns="false"
                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                <ValidationSettings ValidationGroup="vgCommission" />
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgCommission_OnCommand" />
                </ClientSettings>
                <MasterTableView DataSourceID="edsCommission" AutoGenerateColumns="False" CommandItemDisplay="Top"
                    AllowMultiColumnSorting="true" EditMode="InPlace" DataKeyNames="PM_REV_SHARE_COMM_ID, PTY_ID"
                    Width="100%">
                    <CommandItemSettings AddNewRecordText="Add Commission" RefreshText=""  />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.NAME" FilterControlAltText="Filter PARTIES.NAME column"
                            HeaderText="Party Name" SortExpression="PARTIES.NAME" UniqueName="PARTIES.NAME">
                            <InsertItemTemplate>
                                <UC:ucPartyForGrid ID="ucPartyForGrid" runat="server"></UC:ucPartyForGrid>
                                <asp:TextBox ID="txtPtyHidden" runat="server" Style="display: none;"></asp:TextBox>
                                <asp:Label ID="lblPartyStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:CustomValidator ID="cvPartyForGrid" runat="server" ErrorMessage="Please select Party"
                                    Display="Dynamic" type="Decimal" ControlToValidate="txtPtyHidden" ValidateEmptyText="true"
                                    ClientValidationFunction="cvPartyForGrid_ClientValidationFunction" ForeColor="Red"
                                    ValidationGroup="vgCommission"></asp:CustomValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEPartyName" runat="server" SkinID="NoBold" Text='<%# String.Format("{0}{1} ({2})",Eval("PARTIES.NAME"), If(Eval("PARTIES.FIRST_NAME") = "","",", "&Eval("PARTIES.FIRST_NAME")) , Eval("PARTIES.PTY_NUM")) %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPartyName" runat="server" SkinID="NoBold" Text='<%# String.Format("{0}{1} ({2})",Eval("PARTIES.NAME"), If(Eval("PARTIES.FIRST_NAME") = "","",", "&Eval("PARTIES.FIRST_NAME")) , Eval("PARTIES.PTY_NUM")) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="COMM_PERCENTAGE" DataType="System.Decimal"
                            FilterControlAltText="Filter COMM_PERCENTAGE column" HeaderText="Commission %"
                            SortExpression="COMM_PERCENTAGE" UniqueName="COMM_PERCENTAGE">
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbCommPer" runat="server" Width="80%" MaxLength="7"
                                    TabIndex="101" Style="text-align: right;" Text='<%# Bind("COMM_PERCENTAGE") %>'>
                                    <NumberFormat DecimalDigits="2" />
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqCommission" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvCommission" runat="server" ControlToValidate="rntbCommPer"
                                    Display="Dynamic" ErrorMessage="Please enter Commission %" ForeColor="Red" ValidationGroup="vgCommission"></asp:RequiredFieldValidator>
                                <asp:RangeValidator ID="rgCommission" runat="server" ControlToValidate="rntbCommPer"
                                    Type="Double" Display="Dynamic" MinimumValue="0.01" MaximumValue="100" ErrorMessage="Commisssion % should be 0.01 to 100"
                                    ForeColor="Red" ValidationGroup="vgCommission"></asp:RangeValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblECommPer" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("COMM_PERCENTAGE")) %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCommPer" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}", Eval("COMM_PERCENTAGE")) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INT_ACC_ID" FilterControlAltText="Filter INT_ACC_ID column"
                            HeaderText="GL Account" SortExpression="INT_ACC_ID" UniqueName="INT_ACC_ID">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbGLAccount" runat="server" Width="80%" DataSourceID="sdsGLAccount"
                                    OnClientKeyPressing="rcbGLAccount_OnClientKeyPressing" EnableLoadOnDemand="true"
                                    MarkFirstMatch="true" Filter="StartsWith" DataTextField="gl_account" ChangeTextOnKeyBoardNavigation="true"
                                    DataValueField="int_acc_id" EmptyMessage="Select" DropDownWidth="330px" HighlightTemplatedItems="true"
                                    SelectedValue='<%# Bind("INT_ACC_ID") %>' TabIndex="102">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 70px">
                                                    <asp:Label ID="lblGlAccHdr" runat="server" Text="GL Account"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblGLDescHdr" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 70px">
                                                    <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblGLStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ControlToValidate="rcbGLAccount"
                                    ValidationGroup="vgCommission" Display="Dynamic" InitialValue="" ErrorMessage="Please select GL Account"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGlAccount" runat="server" SkinID="NoBold" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" />
                            <ItemStyle VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Effective Date"
                            SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                            <InsertItemTemplate>
                                <telerik:RadDatePicker ID="rdpEffdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        LabelWidth="40%" TabIndex="103">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReqEffdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEffectivedate" runat="server" ControlToValidate="rdpEffdate"
                                    Display="Dynamic" ErrorMessage="Please select Effective date" ForeColor="Red"
                                    ValidationGroup="vgCommission"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvEffDate" runat="server" ControlToValidate="rdpEffdate"
                                    ValidationGroup="vgCommission" ClientValidationFunction="ValidateEffDate"></asp:CustomValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEEffdate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffdate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Termination Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpTermdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="ditermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        LabelWidth="40%" TabIndex="104">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CustomValidator ID="cvEditTermDate" runat="server" ControlToValidate="rdpTermdate"
                                    ClientValidationFunction="cvEditTermdate_ClientValidationFunction" ValidationGroup="vgCommission"
                                    Display="Dynamic" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadDatePicker ID="rdpInsTermdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="diInstermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        LabelWidth="40%" TabIndex="104">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpEffdate"
                                    ValidationGroup="vgCommission" ErrorMessage="Termination Date on or after </br> the Effective Date."
                                    ForeColor="Red" ControlToValidate="rdpInsTermdate" Operator="GreaterThanEqual"
                                    Display="Dynamic"></asp:CompareValidator>
                                <asp:CustomValidator ID="cvInsTermDate" runat="server" ControlToValidate="rdpInsTermdate"
                                    ClientValidationFunction="cvInsertTermDate_ClientValidationFunction" ValidationGroup="vgCommission"
                                    Display="Dynamic" ForeColor="Red" ValidateEmptyText="true"></asp:CustomValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTermdate" runat="server" SkinID="NoBold" Text='<%#  Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                            HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' Width="300px"
                                    ClientEvents-OnBlur="Memo_Blur" TextMode="MultiLine" Rows="2" TabIndex="105"
                                    MaxLength="80">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMemo" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="330px" />
                            <ItemStyle VerticalAlign="Top" Width="330px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn FilterControlAltText="Filter column column" UniqueName="DeleteColumn"
                            ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete {0},{1} ({2}) commission ?"
                            ConfirmTextFields="PARTIES.NAME, PARTIES.FIRST_NAME, PARTIES.PTY_NUM">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCommission" runat="server" DefaultContainerName="PMContractSetup"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PM_REV_SHARE_COMMISSIONS" Where="it.PM_CONTRACT_ID=@PM_CONTRACT_ID"
                Include="PARTIES, INTERFACE_ACCOUNTS">
                <InsertParameters>
                    <asp:Parameter Name="PTY_ID" DbType="Int32" />
                    <asp:ControlParameter Name="PM_CONTRACT_ID" ControlID="hfSelContractID" PropertyName="Value"
                        DbType="Int32" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter Name="PM_CONTRACT_ID" ControlID="hfSelContractID" PropertyName="Value"
                        DbType="Int32" />
                </UpdateParameters>
                <WhereParameters>
                    <asp:ControlParameter Name="PM_CONTRACT_ID" ControlID="hfSelContractID" PropertyName="Value"
                        DbType="Int32" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsGLAccount" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	gl_account
	, description
    , int_acc_id
FROM
	interface_accounts
ORDER BY
    gl_account"></asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfContractEffDate" runat="server" />
            <asp:HiddenField ID="hfContractTermDate" runat="server" />
        </td>
    </tr>
</table>
