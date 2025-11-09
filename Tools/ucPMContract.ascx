<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPMContract.ascx.vb"
    Inherits="Tools_ucPMContract" %>
<asp:HiddenField ID="hfHealthCenterid" runat="server" />
<asp:HiddenField ID="hfRevShareRangeCount" runat="server" />
<asp:HiddenField ID="hfContractCount" runat="server" />
<asp:HiddenField ID="hfEditInsert" runat="server" />
<asp:HiddenField ID="hfKeyValue" runat="server" />
<telerik:RadScriptBlock runat="server" ID="rsbContract">
    <script type="text/javascript">
        var AllowRowSelect = "Y";
        var SelectedIndex;
        var editedProcCode = "";

        function rgContract_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }
        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());


                }
            }
        }


        function rgContract_OnRowSelecting(sender, args) {

            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "ProcGroup" || document.getElementById("<%= hfEditInsert.ClientID %>").value == "RevShare" || document.getElementById("<%= hfEditInsert.ClientID %>").value == "Ranges" || document.getElementById("<%= hfEditInsert.ClientID %>").value == "Commission") {
                    alert("Please save or cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }


        }

        var IsContractEdit = false;
        function CVTermdate_Validate(sender, args) {
            var Effectivedate = $find(sender.id.replace("CVTermdate", "rdpEffdate"));
            var Terminationdate = $find(sender.id.replace("CVTermdate", "rdpTermdate"));

            if (Effectivedate != null) {
                var Effdate = Effectivedate.get_selectedDate();
                var Termdate = Terminationdate.get_selectedDate();
                if (Termdate < Effdate) {

                    args.IsValid = false;

                }
            }
            else {

                var lblEditEffdate = new Date(document.getElementById(sender.id.replace("CVTermdate", "lblEditEffdate")).innerHTML.split('-').join('/'));

                var Termdate = Terminationdate.get_selectedDate();

                if (Termdate < lblEditEffdate) {

                    args.IsValid = false;
                }
            }

        }



        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }



        function rdpEffdate_DateSelected(sender, args) {
            if (sender.get_selectedDate() != null) {
                var effdate = new Date(sender.get_selectedDate());
                var termdate = $find(sender.get_id().replace("rdpEffdate", "rdpTermdate"));
                termdate.set_selectedDate(new Date(effdate.getFullYear() + 1, effdate.getMonth(), effdate.getDate() - 1));
            }
        }



        function AddNewButton_OnClientClick(sender, args) {

            if (document.getElementById("<%= hfHealthCenterid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                return false;

            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "ProcGroup") {

                alert("Please save or cancel Procedure Group");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Commission") {

                alert("Please save or cancel Commission");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "RevShare") {

                alert("Please save or cancel Revenue Share");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Ranges") {

                alert("Please save or cancel Ranges");
                return false;
            }
        }


        function lnkAddContract_OnClientClick(sender, args) {

            if (document.getElementById("<%= hfHealthCenterid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                return false;

            }

            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "ProcGroup") {

                alert("Please save or cancel Procedure Group");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Commission") {

                alert("Please save or cancel Commission");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "RevShare") {

                alert("Please save or cancel Revenue Share");
                return false;
            }
            if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Ranges") {

                alert("Please save or cancel Ranges");
                return false;
            }
        }

        function rgContract_OnCommand(sender, args) {
            var Effectivedate;
            var Terminationdate;


            if (args.get_commandName() == "PerformInsert") {

                Effectivedate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpEffdate");
                Terminationdate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpTermdate");


            }


            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "ProcGroup") {
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    alert("Please save or cancel Procedure Group");
                    args.set_cancel(true);

                }
                if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Commission") {

                    alert("Please save or cancel Commission");
                    args.set_cancel(true);
                }


                if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "RevShare") {

                    alert("Please save or cancel Revenue Share");
                    args.set_cancel(true);
                }
                if (document.getElementById("<%= hfEditInsert.ClientID %>").value == "Ranges") {

                    alert("Please save or cancel Ranges");
                    args.set_cancel(true);
                }






            }


            if (args.get_commandName() == "Delete") {
                if (!IsContractEdit) {
                    args.set_cancel(true);
                    var ContractID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_CONTRACT_ID");
                    wsPMSystem.GetProcGroupCount(ContractID, "Contract",
                                   function GetProcGrpNameSuccess(result) {


                                       if (result == "Error") {
                                           alert("Problem in getting Procedure Group");
                                           args.set_cancel(true);

                                       }



                                       if (result > 0) {
                                           alert("Invoice transactions are created, cannot able to delete.");
                                           args.set_cancel(true);
                                       }

                                       if (result == 0) {
                                           var confirmProcgroup = confirm("Are you sure you want to delete this Contract?");

                                           if (confirmProcgroup) {
                                               IsContractEdit = true;
                                               $find("<%= rgContract.ClientID %>").get_masterTableView().fireCommand("Delete", args.get_commandArgument());

                                           }
                                           else {
                                               IsContractEdit = false;
                                               args.set_cancel(true);
                                           }
                                       }
                                   }

            , function GetProcGrpNameFailure(result) {

                alert(result.get_message());

            });
                }
            }





            if (args.get_commandName() == "Update") {

                Effectivedate = sender.get_masterTableView().get_editItems()[0].findControl("rdpEffdate");
                Terminationdate = sender.get_masterTableView().get_editItems()[0].findControl("rdpTermdate");


            }

            if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {

                if (!Page_ClientValidate("vgContract")) {
                    args.set_cancel(true);
                }
                if (Effectivedate != null) {

                    if (Page_ClientValidate("vgContract")) {

                        if (new Date(Effectivedate.get_selectedDate().getFullYear() + 1, Effectivedate.get_selectedDate().getMonth(), Effectivedate.get_selectedDate().getDate() - 1).format("MM/dd/yyyy") != Terminationdate.get_selectedDate().format("MM/dd/yyyy")) {

                            var confirmPeriod = confirm("Contract period not equal to one year. Are you sure you want to continue?");
                            if (confirmPeriod) {
                                args.set_cancel(false);

                            }
                            else {

                                args.set_cancel(true);
                            }


                        }
                    }

                }

            }



        }

        function EmailIns_Blur(sender, args) {
            var rtbNotes = sender;
            rtbNotes.set_value(rtbNotes.get_value().replace(/\< /g, '<'));
            rtbNotes.set_value(rtbNotes.get_value().replace(/\</g, '< '));
        }


        function rcbTierType_OnClientSelectedIndexChanging(sender, args) {
            if (document.getElementById("<%= hfRevShareRangeCount.ClientID %>").value == "Y") {
                alert("Cannot Change TierType , Revenue Share Exist");
                args.set_cancel(true);
            }
            else
                args.set_cancel(false);
        }


    </script>
</telerik:RadScriptBlock>
<table id="tblContract" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgContract" runat="server" DataSourceID="edsPMContracts" GridLines="none"
                AllowFilteringByColumn="false" Width="100%" AllowSorting="true" AllowAutomaticDeletes="true"
                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" GroupPanelPosition="Top"
                resolvedrendermode="Classic">
                <ClientSettings EnablePostBackOnRowClick="true">
                    <ClientEvents OnCommand="rgContract_OnCommand" OnRowSelecting="rgContract_OnRowSelecting"
                        OnRowClick="rgContract_OnRowClick" />
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="100px"
                        SaveScrollPosition="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgContract" />
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_CONTRACT_ID,TIER_TYPE"
                    ClientDataKeyNames="PM_CONTRACT_ID" CommandItemDisplay="Top" Width="100%" AllowMultiColumnSorting="true"
                    EditMode="InPlace" DataSourceID="edsPMContracts">
                    <CommandItemSettings AddNewRecordText="Add Contract" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 1%">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Contract" OnClientClick="return AddNewButton_OnClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap; width: 5%;">
                                    <asp:LinkButton ID="lnkAddContract" runat="server" Text="Add Contract " CommandName="InitInsert"
                                        OnClientClick="return lnkAddContract_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                </td>
                                <td align="right" width="88%">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="90%" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="5%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="TIER_TYPE" FilterControlAltText="Filter TIER_TYPE column"
                            HeaderText="Tier Type" SortExpression="TIER_TYPE" UniqueName="TIER_TYPE" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbTierType" runat="server" TabIndex="1" EmptyMessage="Select"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" OnPreRender="TierType_PreRender" DropDownWidth="160px"
                                    Width="95%" SelectedValue='<%# Bind("TIER_TYPE")%>' OnClientSelectedIndexChanging="rcbTierType_OnClientSelectedIndexChanging">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="BILLED CLAIM COUNT" Value="BILLED_CLAIM_COUNT" />
                                        <telerik:RadComboBoxItem Text="INS PAID AMOUNT" Value="INS_PAID_AMOUNT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblTiertype" SkinID="NoBold" Text='<%# Eval("TIER_TYPE").ToString.Replace("_"," ") %>'
                                    runat="server" Visible="false"></asp:Label>
                                <asp:Label ID="lblReqTier" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvTierType" runat="server" ControlToValidate="rcbTierType"
                                    Display="Dynamic" ErrorMessage="Please select Tier Type" ForeColor="Red" ValidationGroup="vgContract"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTiertype" runat="server" SkinID="NoBold" Text='<%# Eval("TIER_TYPE").ToString.Replace("_"," ") %>'></asp:Label>
                            </ItemTemplate>
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbTierType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TIER_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbTierType_OnClientSelectedIndexChanged" Width="150px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem Text="BILLED CLAIM COUNT" Value="BILLED_CLAIM_COUNT" />
                                        <telerik:RadComboBoxItem Text="INS PAID AMOUNT" Value="INS_PAID_AMOUNT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbTierType" runat="server">
                                    <script type="text/javascript">
                                        function rcbTierType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("TIER_TYPE", args.get_item().get_value(), "NoFilter");
                                            else

                                                tableView.filter("TIER_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="170px" />
                            <ItemStyle VerticalAlign="Top" Width="170px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INVOICING_TYPE" FilterControlAltText="Filter INVOICING_TYPE column"
                            HeaderText="Invoicing Type" SortExpression="INVOICING_TYPE" UniqueName="INVOICING_TYPE"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbInvoiceType" TabIndex="2" runat="server" EmptyMessage="Select"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" OnPreRender="InvType_PreRender" DropDownWidth="100px"
                                    Width="80%" SelectedValue='<%# Bind("INVOICING_TYPE")%>'>
                                    <Items>
                                        <telerik:RadComboBoxItem Text="DUE FROM" Value="DUE_FROM" />
                                        <telerik:RadComboBoxItem Text="DUE TO" Value="DUE_TO" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblEditInvType" SkinID="NoBold" Text='<%# Eval("INVOICING_TYPE").ToString.Replace("_"," ") %>'
                                    OnPreRender="lblInvType_PreRender" runat="server"></asp:Label>
                                <asp:Label ID="lblReqInvoice" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvInvoiceType" runat="server" ControlToValidate="rcbInvoiceType"
                                    Display="Dynamic" ErrorMessage="Please select Invoicing Type" ForeColor="Red"
                                    ValidationGroup="vgContract"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblInvoicingType" runat="server" SkinID="NoBold" Text='<%# Eval("INVOICING_TYPE").ToString.Replace("_"," ") %>'></asp:Label>
                            </ItemTemplate>
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbInvoiceType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INVOICING_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbInvoiceType_OnClientSelectedIndexChanged" Width="85px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem Text="DUE FROM" Value="DUE_FROM" />
                                        <telerik:RadComboBoxItem Text="DUE TO" Value="DUE_TO" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbInvType" runat="server">
                                    <script type="text/javascript">
                                        function rcbInvoiceType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("INVOICING_TYPE", args.get_item().get_value(), "NoFilter");
                                            else

                                                tableView.filter("INVOICING_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="130px" />
                            <ItemStyle VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            AutoPostBackOnFilter="true" FilterControlAltText="Filter EFFECTIVE_DATE column"
                            HeaderText="Effective Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpEffdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    OnPreRender="Effdate_PreRender" Width="100px" ClientEvents-OnDateSelected="rdpEffdate_DateSelected"
                                    MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="3" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEditEffdate" SkinID="NoBold" Style="vertical-align: top" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    OnPreRender="lblEffdate_PreRender" runat="server" Visible="false"></asp:Label>
                                <asp:Label ID="lblReqEffdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEffdate" runat="server" ControlToValidate="rdpEffdate"
                                    Width="100px" Display="Dynamic" ErrorMessage="Please select Effective Date" ValidationGroup="vgContract"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffectivedate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="125px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="125px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            AutoPostBackOnFilter="true" FilterControlAltText="Filter TERMINATION_DATE column"
                            HeaderText="Termination Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpTermdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    OnPreRender="Termdate_PreRender" Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="ditermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="4" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReqTermdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvtermdate" runat="server" ControlToValidate="rdpTermdate"
                                    Display="Dynamic" ErrorMessage="Please select Termination Date" ValidationGroup="vgContract"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="CVTermdate" EnableClientScript="true" runat="server" Display="Dynamic"
                                    ForeColor="Red" ErrorMessage="Termination Date should be greater than Effective Date"
                                    ValidationGroup="vgContract" ControlToValidate="rdpTermdate" ClientValidationFunction="CVTermdate_Validate">
                                </asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblterminationdate" SkinID="NoBold" runat="server" Text='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="125px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="125px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PAYEE_NAME" FilterControlAltText="Filter PAYEE_NAME column"
                            FilterControlWidth="80%" HeaderText="Recipient Name" SortExpression="PAYEE_NAME"
                            UniqueName="PAYEE_NAME" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbPayeeName" runat="server" Width="95%" MaxLength="255"
                                    OnPreRender="PayeeName_PreRender" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ClientEvents-OnBlur="EmailIns_Blur" TabIndex="5" Text='<%# Bind("PAYEE_NAME") %>'>
                                </telerik:RadTextBox>
                                <asp:Label ID="lblReqPayee" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvPayeeName" runat="server" ControlToValidate="rtbPayeeName"
                                    Display="Dynamic" ErrorMessage="Please enter Recipient Name" ValidationGroup="vgContract"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPayeeName" SkinID="NoBold" runat="server" Text='<%# Bind("PAYEE_NAME") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="200px" />
                            <ItemStyle VerticalAlign="Top" Width="200px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PAYEE_ADDRESS" FilterControlAltText="Filter PAYEE_ADDRESS column"
                            FilterControlWidth="80%" HeaderText="Recipient Address" SortExpression="PAYEE_ADDRESS"
                            UniqueName="PAYEE_ADDRESS" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbPayeeAddress" runat="server" Width="95%" TextMode="MultiLine"
                                    OnPreRender="PayAddress_PreRender" MaxLength="4000" ClientEvents-OnBlur="EmailIns_Blur"
                                    TabIndex="6" Text='<%# Bind("PAYEE_ADDRESS") %>'>
                                </telerik:RadTextBox>
                                <asp:Label ID="lblReqPayeeAdd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvPayeeNameAddress" runat="server" ControlToValidate="rtbPayeeAddress"
                                    Display="Dynamic" ErrorMessage="Please enter Recipient Address" ValidationGroup="vgContract"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPayeeAddress" SkinID="NoBold" runat="server" Text='<%# Bind("PAYEE_ADDRESS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="250px" />
                            <ItemStyle VerticalAlign="Top" Width="250px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MAILING_INSTRUCTIONS" FilterControlAltText="Filter MAILING_INSTRUCTIONS column"
                            FilterControlWidth="80%" HeaderText="Mailing Instructions" SortExpression="MAILING_INSTRUCTIONS"
                            UniqueName="MAILING_INSTRUCTIONS" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMailing" runat="server" Width="90%" TextMode="MultiLine"
                                    OnPreRender="Mail_PreRender" MaxLength="4000" ClientEvents-OnBlur="EmailIns_Blur"
                                    TabIndex="8" Text='<%# Bind("MAILING_INSTRUCTIONS") %>'>
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMailingInstruction" SkinID="NoBold" runat="server" Text='<%# Bind("MAILING_INSTRUCTIONS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="250px" />
                            <ItemStyle VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn FilterControlAltText="Filter column column" ButtonType="ImageButton"
                            UniqueName="DeleteColumn" CommandName="Delete">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Label ID="lblError" runat="server"></asp:Label>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsPMContracts" runat="server" 
    DefaultContainerName="PMContractSetup" EnableDelete="True" EnableFlattening="False"
    OrderBy="it.EFFECTIVE_DATE DESC" EnableInsert="True" EnableUpdate="True" EntitySetName="PM_CONTRACTS">
    <InsertParameters>
        <asp:ControlParameter ControlID="hfHealthcenterid" Name="HC_ID" DbType="Int32" PropertyName="Value" />
    </InsertParameters>
    <UpdateParameters>
        <asp:ControlParameter ControlID="hfHealthcenterid" Name="HC_ID" DbType="Int32" PropertyName="Value" />
    </UpdateParameters>
</asp:EntityDataSource>
