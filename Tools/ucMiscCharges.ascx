<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucMiscCharges.ascx.vb"
    Inherits="Tools_ucMiscCharges" %>
<asp:HiddenField ID="hfMCHealthCtrid" runat="server" />
<asp:HiddenField ID="hfMiscChargeKeyValue" runat="server" />
<telerik:RadScriptBlock ID="rsbMiscCharge" runat="server">
    <script type="text/javascript" language="javascript">
        var IsMiscEdit = false;
        function rgMiscCharges_OnCommand(sender, args) {
            if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {

                if (!Page_ClientValidate("vgMiscCharges")) {
                    args.set_cancel(true);
                }
            }


            if (args.get_commandName() == "PerformInsert") {
                if (Page_ClientValidate("vgMiscCharges")) {
                    Effectivedate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpfromdate").get_selectedDate();
                    Terminationdate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpInstodate").get_selectedDate();

                    if (Effectivedate > Terminationdate) {
                        var confirmPeriod = confirm("To Date  is less than From Date. Are you sure you want to continue?");
                        if (confirmPeriod) {
                            args.set_cancel(false);
                        }
                        else {
                            args.set_cancel(true);
                        }
                    }
                }
            }


            if (args.get_commandName() == "Update") {
                if (Page_ClientValidate("vgMiscCharges")) {
                    var SelTodate = sender.get_masterTableView().get_editItems()[0].findControl("rdptodate").get_selectedDate();
                    var EditFromdate = sender.get_masterTableView().get_editItems()[0].findControl("rdpEditfromdate");
                    if (EditFromdate != null) {
                        var SelFromdate = sender.get_masterTableView().get_editItems()[0].findControl("rdpEditfromdate").get_selectedDate();

                        if (SelFromdate > SelTodate) {

                            var confirmPeriod = confirm("To Date is less than From Date. Are you sure you want to continue?");
                            if (confirmPeriod) {
                                args.set_cancel(false);
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                    }

                    var lblFromdate = sender.get_masterTableView().get_editItems()[0].findElement("lblFromdate");

                    if (lblFromdate != null) {
                        var SelFromdate = new Date(lblFromdate.innerHTML.split('-').join('/'));

                        // var SelFromdate = sender.get_masterTableView().get_editItems()[0].findControl("lblFromdate").get_selectedDate().innerHTML.split('-').join('/');
                        //                        if (SelFromdate > SelTodate) {

                        //                            var confirmPeriod = confirm("To Date is less than From Date. Are you sure you want to continue?");
                        //                            if (confirmPeriod) {
                        //                                args.set_cancel(false);
                        //                            }
                        //                            else {
                        //                                args.set_cancel(true);
                        //                            }
                        //                        }
                    }
                }
            }

            if (document.getElementById("<%= hfMCHealthCtrid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                args.set_cancel(true);

            }

            if (args.get_commandName() == "Edit") {
                var BillAmt = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("BILLED_AMOUNT");

            }



            if (args.get_commandName() == "Delete") {
                if (!IsMiscEdit) {
                    args.set_cancel(true);
                    var HCMiscChargeId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_HC_MISC_CHARGE_ID");

                    wsPMSystem.GetProcGroupCount(HCMiscChargeId, "MiscCharge",
                                   function GetMiscChargeSuccess(result) {

                                       if (result == "Error") {
                                           alert("Problem in Deleting Misc Charges");
                                           args.set_cancel(true);

                                       }


                                       if (result > 0) {
                                           alert("Invoice transactions are created, cannot able to delete.");
                                           args.set_cancel(true);
                                       }

                                       if (result == 0) {
                                           var MiscChargeCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_MISC_CHARGES.PM_MISC_CHARGE_CODE");

                                           var confirmProcgroup = confirm("Are you sure you want to delete this Misc Charge - " + MiscChargeCode + "?");

                                           if (confirmProcgroup) {
                                               IsMiscEdit = true;
                                               $find("<%= rgMiscCharges.ClientID %>").get_masterTableView().fireCommand("Delete", args.get_commandArgument());

                                           }
                                           else {
                                               IsMiscEdit = false;
                                               args.set_cancel(true);
                                           }
                                       }
                                   }

            , function GetMiscChargesFailure(result) {

                alert(result.get_message());

            });
                }
            }

            if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }

        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rcbMiscCode_OnClientSelectedIndexChanged(sender, args) {
            var rcbMiscCode = sender.get_id();
            var lblInvDesc = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            var lblInvoiceDesc = lblInvDesc.replace("<em>", "").replace("</em>", "");
            $find(rcbMiscCode.replace("rcbMiscCode", "rtbInvDesc")).set_value(lblInvoiceDesc);
            document.getElementById(sender.get_id().replace("rcbMiscCode", "lblTypeIns")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblType").innerHTML;
        }



        //Validation for monthly Charge amount and total amount

        function Validate_MonthCharge(sender, args) {

            var totalamount = $find(sender.id.replace("cusMonthCharge", "rntbTotAmt")).get_value();
            var totalamountText = $find(sender.id.replace("cusMonthCharge", "rntbTotAmt"))._displayText;


            var monthCharge = $find(sender.id.replace("cusMonthCharge", "rntbMonChargeAmt")).get_value();
            var monthChargeText = $find(sender.id.replace("cusMonthCharge", "rntbMonChargeAmt"))._displayText;

            if (totalamount > 0 && monthCharge > 0) {

                if (monthCharge > totalamount) {

                    alert("Monthly Charge Amount should be in the range " + 0.01 + " to " + totalamountText);
                    args.IsValid = false;
                }
            }
            if (totalamount < 0 && monthCharge < 0) {

                if (monthCharge < totalamount) {

                    alert("Monthly Charge Amount should be in the range " + -0.01 + " to " + totalamountText);
                    args.IsValid = false;
                }
            }

            if (totalamount > 0 && monthCharge < 0) {
                alert("Monthly Charge Amount should be in the range " + 0.01 + " to " + totalamountText);
                args.IsValid = false;
            }

            if (totalamount < 0 && monthCharge > 0) {
                alert("Monthly Charge Amount should be in the range " + -0.01 + " to " + totalamountText);
                args.IsValid = false;
            }

            //            if (totalamount == 0 && monthCharge > 0) {
            //                alert("Monthly Charge Amount Should not exceed Total Amount");
            //                args.IsValid = false;
            //            }
        }

        function Validate_EditMonthCharge(sender, args) {

            var totalamount = $find(sender.id.replace("cusEditMonthCharge", "rtbTotalAmt")).get_value();
            var totalamountText = $find(sender.id.replace("cusEditMonthCharge", "rtbTotalAmt"))._displayText;
            var monthCharge = $find(sender.id.replace("cusEditMonthCharge", "rtbMonthAmt")).get_value();
            var monthChargeText = $find(sender.id.replace("cusEditMonthCharge", "rtbMonthAmt"))._displayText;

            if (totalamount > 0 && monthCharge > 0) {

                if (monthCharge > totalamount) {

                    alert("Monthly Charge Amount should be in the range " + 0.01 + " to " + totalamountText);
                    args.IsValid = false;
                }
            }
            if (totalamount < 0 && monthCharge < 0) {

                if (monthCharge < totalamount) {

                    alert("Monthly Charge Amount should be in the range " + -0.01 + " to " + totalamountText);
                    args.IsValid = false;
                }
            }

            if (totalamount > 0 && monthCharge < 0) {
                alert("Monthly Charge Amount should be in the range " + 0.01 + " to " + totalamountText);
                args.IsValid = false;
            }

            if (totalamount < 0 && monthCharge > 0) {
                alert("Monthly Charge Amount should be in the range " + -0.01 + " to " + totalamountText);
                args.IsValid = false;
            }


        }



        function rcbMiscCode_Load(sender) {
            sender.get_inputDomElement().focus();
        }


        function Onload(sender) {
            sender.focus();
        }
        function rcbMiscCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());


                }
            }
        }

        function cvEditToDate_ClientValidationFunction(sender, args) {
            var lastBilledAmt = parseInt(document.getElementById(sender.id.replace("cvEditToDate", "lblBillAmt")).innerHTML);
            if (lastBilledAmt > 0) {
                var lastBillDate = new Date(document.getElementById(sender.id.replace("cvEditToDate", "lblBilldate")).innerHTML.split("-").join("/"));
                var billPrevDate = new Date(lastBillDate.setDate(lastBillDate.getDate() - 1));
                var SelTodate = $find(sender.id.replace("cvEditToDate", "rdptodate")).get_selectedDate();

                if (SelTodate < billPrevDate) {
                    sender.innerHTML = "Please select To Date '" + billPrevDate.format('MM-dd-yyyy') + "' or later.";
                    args.IsValid = false;
                    return false;
                }
            }

        }
    </script>
</telerik:RadScriptBlock>
<table id="tblMiscCharges" width="100%" runat="server" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgMiscCharges" runat="server" DataSourceID="edsMiscCharges"
                AllowFilteringByColumn="false" Width="100%" AllowSorting="true" AllowAutomaticInserts="true"
                AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" GroupPanelPosition="Top"
                resolvedrendermode="Classic">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgMiscCharges_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgMiscCharges" />
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PM_HC_MISC_CHARGE_ID,BILLED_AMOUNT"
                    ClientDataKeyNames="PM_HC_MISC_CHARGE_ID,PM_MISC_CHARGES.PM_MISC_CHARGE_CODE,BILLED_AMOUNT"
                    AllowMultiColumnSorting="true" Width="100%" EditMode="InPlace" DataSourceID="edsMiscCharges">
                    <CommandItemSettings AddNewRecordText="Add Misc Charge" RefreshText="" />
                    <CommandItemTemplate>
                        <table id="tblCmdProvider" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkMiscCharges" runat="server" Text="Add Misc Charge" CommandName="InitInsert"
                                        SkinID="NoBold"></asp:LinkButton>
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PM_MISC_CHARGES.PM_MISC_CHARGE_CODE" FilterControlAltText="Filter PM_MISC_CHARGES.PM_MISC_CHARGE_CODE column"
                            HeaderText="Misc Charge Code" SortExpression="PM_MISC_CHARGES.PM_MISC_CHARGE_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                            AutoPostBackOnFilter="True" UniqueName="PM_MISC_CHARGES.PM_MISC_CHARGE_CODE">
                            <EditItemTemplate>
                                <asp:Label ID="lblMiscCode" SkinID="NoBold" runat="server" Text='<%# Eval("PM_MISC_CHARGES.PM_MISC_CHARGE_CODE")%>'>
                                </asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbMiscCode" runat="server" DataSourceID="sdsMiscCharges"
                                    OnClientLoad="rcbMiscCode_Load" Width="130px" TabIndex="1" EmptyMessage="Select"
                                    SelectedValue='<%# Bind("PM_MISC_CHARGE_ID") %>' Filter="Contains" HighlightTemplatedItems="true"
                                    MarkFirstMatch="true" DataTextField="PM_MISC_CHARGE_CODE" OnClientKeyPressing="rcbMiscCode_OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" DataValueField="PM_MISC_CHARGE_ID" DropDownWidth="400px"
                                    OnClientSelectedIndexChanged="rcbMiscCode_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px">
                                                    <asp:Label ID="lblMiscCode" runat="server" Text="Misc Charge Code"></asp:Label>
                                                </td>
                                                <td style="width: 150px">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lbltype" runat="server" Text="Type"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px; text-align: left;" valign="top">
                                                    <asp:Label ID="lblMiscChargeCode" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGE_CODE")%>'></asp:Label>
                                                </td>
                                                <td style="width: 150px; text-align: left;" valign="top">
                                                    <asp:Label ID="lblMiscDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION")%>'></asp:Label>
                                                </td>
                                                <td style="width: 100px" valign="top">
                                                    <asp:Label ID="lblType" runat="server" SkinID="NoBold" Text='<%# Eval("CHARGE_TYPE")%>'></asp:Label>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqMiscDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvMiscDesc" runat="server" ControlToValidate="rcbMiscCode"
                                    Display="Dynamic" ErrorMessage="Please select Misc Charge Code" ForeColor="Red"
                                    ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMiscChargecode" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGES.PM_MISC_CHARGE_CODE")%>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" Width="160px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INV_DESCRIPTION" FilterControlAltText="Filter INV_DESCRIPTION column"
                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="True"
                            FilterControlWidth="70%" HeaderText="Invoice Desc" SortExpression="INV_DESCRIPTION"
                            UniqueName="INV_DESCRIPTION">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbInvDesc" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="152px" MaxLength="255" Text='<%# Bind("INV_DESCRIPTION") %>' ClientEvents-OnLoad="Onload">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblReqInvDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvInvDesc" runat="server" ControlToValidate="rtbInvDesc"
                                    Display="Dynamic" ErrorMessage="Please enter Invoice Description" ForeColor="Red"
                                    ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblInvDesc" runat="server" SkinID="NoBold" Text='<%# Eval("INV_DESCRIPTION") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="180px" />
                            <ItemStyle VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TOTAL_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter TOTAL_AMOUNT column"
                            CurrentFilterFunction="EqualTo" AllowFiltering="true" AutoPostBackOnFilter="True"
                            FilterControlWidth="70%" HeaderText="Total Amount" SortExpression="TOTAL_AMOUNT"
                            UniqueName="TOTAL_AMOUNT">
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbTotAmt" runat="server" MaxLength="12" Width="75px"
                                    NumberFormat-DecimalDigits="2" NumberFormat-DecimalSeparator="." ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="3" Style="text-align: right;" Text='<%# Bind("TOTAL_AMOUNT") %>'>
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqTotalAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvTotalAmt" runat="server" ControlToValidate="rntbTotAmt"
                                    Display="Dynamic" ErrorMessage="Please enter Total Amount" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblTotalAmt" runat="server" Text='<%#  string.Format("{0:n2}", Eval("TOTAL_AMOUNT")) %>'
                                    SkinID="NoBold"></asp:Label>
                                <telerik:RadNumericTextBox ID="rtbTotalAmt" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    NumberFormat-DecimalDigits="2" NumberFormat-DecimalSeparator="." Width="75px"
                                    Text='<%# Bind("TOTAL_AMOUNT") %>' Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqEditTotalAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEditTotalAmt" runat="server" ControlToValidate="rtbTotalAmt"
                                    Display="Dynamic" ErrorMessage="Please enter Total Amount" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTotalAmt" runat="server" SkinID="NoBold" Text='<%# string.Format("{0:n2}",Eval("TOTAL_AMOUNT")) %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                            <HeaderStyle Font-Bold="true" Wrap="true" HorizontalAlign="Center" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MONTHLY_CHARGE_AMOUNT" DataType="System.Decimal"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AllowFiltering="true"
                            AutoPostBackOnFilter="True" FilterControlAltText="Filter MONTHLY_CHARGE_AMOUNT column"
                            HeaderText="Monthly Charge Amount" SortExpression="MONTHLY_CHARGE_AMOUNT" UniqueName="MONTHLY_CHARGE_AMOUNT">
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbMonChargeAmt" MaxLength="12" runat="server" Width="75px"
                                    NumberFormat-DecimalDigits="2" NumberFormat-DecimalSeparator="." ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="4" Style="text-align: right;" Text='<%# Bind("MONTHLY_CHARGE_AMOUNT") %>'>
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqMonthCharge" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvMonthCharge" runat="server" ControlToValidate="rntbMonChargeAmt"
                                    Display="Dynamic" ErrorMessage="Please enter Monthly Charge Amount" ForeColor="Red"
                                    ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cusMonthCharge" runat="server" ControlToValidate="rntbMonChargeAmt"
                                    ValidationGroup="vgMiscCharges" ClientValidationFunction="Validate_MonthCharge"></asp:CustomValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblMonCharge" runat="server" SkinID="NoBold" Text='<%#  string.Format("{0:n2}",Eval("MONTHLY_CHARGE_AMOUNT")) %>'></asp:Label>
                                <telerik:RadNumericTextBox ID="rtbMonthAmt" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-align: right;" NumberFormat-DecimalDigits="2" NumberFormat-DecimalSeparator="."
                                    Width="75px" Text='<%# Bind("MONTHLY_CHARGE_AMOUNT") %>'>
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblEditReqMonthCharge" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEditMonthCharge" runat="server" ControlToValidate="rtbMonthAmt"
                                    Display="Dynamic" ErrorMessage="Please enter Monthly Charge Amount" ForeColor="Red"
                                    ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cusEditMonthCharge" runat="server" ControlToValidate="rtbMonthAmt"
                                    ValidationGroup="vgMiscCharges" ClientValidationFunction="Validate_EditMonthCharge"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMonthCharge" runat="server" SkinID="NoBold" Text='<%# string.Format("{0:n2}", Eval("MONTHLY_CHARGE_AMOUNT")) %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                            <HeaderStyle Font-Bold="true" Wrap="true" HorizontalAlign="Center" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="FROM_DATE" DataType="System.DateTime" FilterControlAltText="Filter FROM_DATE column"
                            AllowFiltering="true" AutoPostBackOnFilter="True" HeaderText="From Date" SortExpression="FROM_DATE"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" UniqueName="FROM_DATE">
                            <InsertItemTemplate>
                                <telerik:RadDatePicker ID="rdpfromdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("FROM_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="5" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReqFromdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvFromdate" runat="server" ControlToValidate="rdpfromdate"
                                    Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblFromdate" runat="server" SkinID="NoBold" Text='<%# Bind("FROM_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                <telerik:RadDatePicker ID="rdpEditfromdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("FROM_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="5" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReqFromdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEditfromdate" runat="server" ControlToValidate="rdpEditfromdate"
                                    Display="Dynamic" ErrorMessage="Please select From Date" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                                <%--<asp:CustomValidator ID="cvtoDate" runat="server" ControlToValidate="rdptodate" ClientValidationFunction="cvEditTermDate_ClientValidationFunction"
                                    ValidationGroup="vgMiscCharges" Display="Dynamic" ForeColor="Red"></asp:CustomValidator>--%>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblfromdate" runat="server" SkinID="NoBold" Text='<%# Bind("FROM_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="130px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TO_DATE" DataType="System.DateTime" FilterControlAltText="Filter TO_DATE column"
                            AllowFiltering="true" AutoPostBackOnFilter="True" HeaderText="To Date" SortExpression="TO_DATE"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" UniqueName="TO_DATE">
                            <InsertItemTemplate>
                                <telerik:RadDatePicker ID="rdpInstodate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("TO_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="ditermdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="6" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblRequTodate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvTodate" runat="server" ControlToValidate="rdpInstodate"
                                    Display="Dynamic" ErrorMessage="Please select To Date" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                                <%--<asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpfromdate"
                                    ValidationGroup="vgMiscCharges" ErrorMessage="To Date on or after </br> the From date."
                                    ForeColor="Red" ControlToValidate="rdpInstodate" Operator="GreaterThanEqual"
                                    Display="Dynamic"></asp:CompareValidator>--%>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdptodate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                    Width="100px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("TO_DATE","{0:MM-dd-yyyy}") %>'>
                                    <DateInput ID="ditermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReqTodate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEditTodate" runat="server" ControlToValidate="rdptodate"
                                    Display="Dynamic" ErrorMessage="Please select To Date" ForeColor="Red" ValidationGroup="vgMiscCharges"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvEditToDate" runat="server" ControlToValidate="rdptodate"
                                    ErrorMessage="Please select" Display="Dynamic" ValidationGroup="vgMiscCharges"
                                    ForeColor="Red" ClientValidationFunction="cvEditToDate_ClientValidationFunction"
                                    ValidateEmptyText="true"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTodate" SkinID="NoBold" runat="server" Text='<%# Bind("TO_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="130px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INCLUDE_IN_REV_SHARE_FLAG" FilterControlAltText="Filter INCLUDE_IN_REV_SHARE_FLAG column"
                            AllowFiltering="true" HeaderText="Include in Rev Share?" SortExpression="INCLUDE_IN_REV_SHARE_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                            UniqueName="INCLUDE_IN_REV_SHARE_FLAG">
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkInRevShare" runat="server" TabIndex="7" Checked='<%# IF(Eval("INCLUDE_IN_REV_SHARE_FLAG") Is DBNull.Value, "False", IIF(Eval("INCLUDE_IN_REV_SHARE_FLAG") = "Y", "True", "False")) %>' />
                            </InsertItemTemplate>
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbInclude" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCLUDE_IN_REV_SHARE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbInclude_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbInclude" runat="server">
                                    <script type="text/javascript">
                                        function rcbInclude_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("INCLUDE_IN_REV_SHARE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("INCLUDE_IN_REV_SHARE_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkEditInRevShare" runat="server" Enabled="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Checked='<%# IF(Eval("INCLUDE_IN_REV_SHARE_FLAG") Is DBNull.Value, "False", IIF(Eval("INCLUDE_IN_REV_SHARE_FLAG") = "Y", "True", "False")) %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkInRevShare" runat="server" Enabled="false" Checked='<%# IF(Eval("INCLUDE_IN_REV_SHARE_FLAG") Is DBNull.Value, "False", IIF(Eval("INCLUDE_IN_REV_SHARE_FLAG") = "Y", "True", "False")) %>' />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="BILLED_AMOUNT" FilterControlAltText="Filter BILLED_AMOUNT column"
                            AllowFiltering="true" AutoPostBackOnFilter="True" HeaderText="Billed so far"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" SortExpression="BILLED_AMOUNT"
                            UniqueName="BILLED_AMOUNT">
                            <EditItemTemplate>
                                <asp:Label ID="lblBillAmt" runat="server" SkinID="NoBold" Text='<%#  string.Format("{0:n2}",Eval("BILLED_AMOUNT")) %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBilledAmt" runat="server" SkinID="NoBold" Text='<%#  string.Format("{0:n2}",Eval("BILLED_AMOUNT")) %>'>  </asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_BILLED_DATE" HeaderText="Last Billed Date"
                            FilterControlAltText="Filter LAST_BILLED_DATE column" CurrentFilterFunction="EqualTo"
                            AllowFiltering="true" AutoPostBackOnFilter="True" FilterControlWidth="70%" SortExpression="LAST_BILLED_DATE"
                            UniqueName="LAST_BILLED_DATE">
                            <EditItemTemplate>
                                <asp:Label ID="lblBilldate" runat="server" SkinID="NoBold" Text='<%# Bind("LAST_BILLED_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBilleddate" runat="server" SkinID="NoBold" Text='<%# Bind("LAST_BILLED_DATE","{0:MM-dd-yyyy}") %>'>  </asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION"
                            HeaderText="Type" FilterControlAltText="Filter PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION column"
                            CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="True"
                            FilterControlWidth="70%" SortExpression="PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION"
                            UniqueName="PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION">
                            <InsertItemTemplate>
                                <asp:Label ID="lblTypeIns" runat="server" SkinID="NoBold" Text=""></asp:Label>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblTypeEdit" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lbltype" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION") %>'>  </asp:Label>
                            </ItemTemplate>
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn FilterControlAltText="Filter column column" CommandName="Delete"
                            ButtonType="ImageButton" UniqueName="DeleteColumn">
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="30px" />
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="30px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsMiscCharges" runat="server" DefaultContainerName="PMContractSetup"
    EnableDelete="True" EnableFlattening="False" OrderBy="it.FROM_DATE DESC,it.PM_MISC_CHARGES.PM_MISC_CHARGE_CODE ASC"
    Include="PM_MISC_CHARGES,PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES" EnableInsert="True"
    EnableUpdate="True" EntitySetName="PM_HC_MISC_CHARGES">
    <InsertParameters>
        <asp:Parameter Name="INCLUDE_IN_REV_SHARE_FLAG" DbType="String" />
        <asp:ControlParameter ControlID="hfMCHealthCtrid" Name="HC_ID" DbType="Int32" PropertyName="Value" />
    </InsertParameters>
    <UpdateParameters>
        <asp:Parameter Name="INCLUDE_IN_REV_SHARE_FLAG" DbType="String" />
        <asp:ControlParameter ControlID="hfMCHealthCtrid" Name="HC_ID" DbType="Int32" PropertyName="Value" />
    </UpdateParameters>
</asp:EntityDataSource>
<asp:SqlDataSource ID="sdsMiscCharges" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
            PMC.PM_MISC_CHARGE_ID
           , PMC.PM_MISC_CHARGE_CODE
           , PMC.DESCRIPTION   
           , PMCT.DESCRIPTION   CHARGE_TYPE
           FROM
           PM_MISC_CHARGES PMC 
           LEFT JOIN PM_MISC_CHARGE_TYPES PMCT ON (PMC.PM_MISC_CHRG_TYP_ID = PMCT.PM_MISC_CHRG_TYP_ID) 
           WHERE
           PMC.DISPLAY_FLAG='Y'
           ORDER BY
           PMC.DISPLAY_SEQ"></asp:SqlDataSource>
