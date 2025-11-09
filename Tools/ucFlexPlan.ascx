<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFlexPlan.ascx.vb" Inherits="Tools_ucFlexPlan" %>
<%@ Register Src="~/Tools/ucPlanPayrollSchedule.ascx" TagName="ucPlanPayrollSchedule"
    TagPrefix="UC" %>
<div id="divFlex" runat="server">
    <telerik:RadScriptBlock ID="rsbFlexPlan" runat="server">
        <script type="text/javascript">
            var validateCycle = "Y";
            var validatePayrolCycle = "Y";
            var validateDebitCardFlag = "Y";
            var editedIndex;
            var FlexBenefIndex;

            function rgPlnPayrolCycle_OnCommand(sender, args) {
                editedIndex = args.get_commandArgument();
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgFlexPlanCycle")) {
                        args.set_cancel(true);
                    }
                    else {
                        var rcbCycleType = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbCycleType");
                        var rntbDayOfMoth = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rntbDayOfMoth");
                        var rntbDayOfMothSem = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rntbDayOfMothSem");
                        var rcbDayOfWeek = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbDayOfWeek");
                        var PlanPayrollEffDate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpPlnCyclEffDate").get_selectedDate().format("dd-MMM-yyyy");
                        var rdpPlnCyclTermDate = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rdpPlnCyclTermDate").get_selectedDate();
                        var PlanEffDate = document.getElementById("<%=hfPlanPeriod.ClientID %>").value.split("|")[0];
                        var PlanTermDate = document.getElementById("<%=hfPlanPeriod.ClientID %>").value.split("|")[1];

                        if (rdpPlnCyclTermDate != null) {
                            PlanPayrollTermDate = rdpPlnCyclTermDate.format("dd-MMM-yyyy");
                        }
                        else {
                            PlanPayrollTermDate = PlanTermDate;
                        }

                        if (validatePayrolCycle == "Y") {
                            //validate_payroll_cycle_dates
                            if (PlanPayrollEffDate != "") {
                                args.set_cancel(true);
                                wsGroups.validate_payrol_cycle_dates(PlanPayrollEffDate, PlanPayrollTermDate, PlanEffDate, PlanTermDate,
                                        function getCycleSuccess(result) {
                                            if (result == "SUCCESS") {
                                                wsGroups.validate_cycle_types(rcbCycleType.get_text(), rcbDayOfWeek.get_value(), rntbDayOfMoth.get_value(), rntbDayOfMothSem.get_value(), getSuccess, getfailure)
                                            }
                                            else {
                                                alert(result);
                                            }
                                        }, getfailure);
                            }
                        }

                    }

                }

                if (args.get_commandName() == "Update") {
                    var rdpPlnCyclTermDate = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rdpPlnCyclTermDate")).get_selectedDate();
                    var lblEditPlnCycEffDate = document.getElementById(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblEditPlnCycEffDate")).innerHTML;
                    var pln_cyc_id = $find(sender.get_id()).get_masterTableView().get_editItems()[0].getDataKeyValue("pln_cyc_id");
                    var PlanEffDate = document.getElementById("<%=hfPlanPeriod.ClientID %>").value.split("|")[0];
                    var PlanTermDate = document.getElementById("<%=hfPlanPeriod.ClientID %>").value.split("|")[1];
                    if (validatePayrolCycle == "Y") {
                        if (rdpPlnCyclTermDate != null) {
                            args.set_cancel(true);
                            wsGroups.validate_payrol_cycle_dates(lblEditPlnCycEffDate, rdpPlnCyclTermDate.format("dd-MMM-yyyy"), PlanEffDate, PlanTermDate,
                                        function getCycleUpSuccess(result) {
                                            if (result == "SUCCESS") {
                                                wsGroups.termination_message(rdpPlnCyclTermDate.format("dd-MMM-yyyy"), pln_cyc_id, getEditSuccess, getfailure)
                                            }
                                            else {
                                                alert(result);
                                            }
                                        }, getfailure);
                        }
                        else if (rdpPlnCyclTermDate == null) {
                            args.set_cancel(true);
                            wsGroups.cleanup_payroll_transactions(rdpPlnCyclTermDate, pln_cyc_id, getCleanEditSuccess, getfailure)
                        }
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }
            function getCleanEditSuccess(result) {
                if (result == "SUCCESS") {
                    validatePayrolCycle = "N";
                    var masterTable = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("Update", editedIndex);
                    validatePayrolCycle = "Y";
                }
                else {
                    alert(result);
                }
            }
            function getEditSuccess(result) {
                var rdpPlnCyclTermDate = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_editItems()[0].findControl("rdpPlnCyclTermDate").get_selectedDate()
                if (rdpPlnCyclTermDate != null) {
                    rdpPlnCyclTermDate = rdpPlnCyclTermDate.format("MM-dd-yyyy");
                }
                var pln_cyc_id = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_editItems()[0].getDataKeyValue("pln_cyc_id");
                if (result == "SUCCESS") {
                    validatePayrolCycle = "N";
                    wsGroups.cleanup_payroll_transactions(rdpPlnCyclTermDate, pln_cyc_id, getCleanEditSuccess, getfailure);
                }
                else if (result != "SUCCESS") {
                    validatePayrolCycle = "N";
                    alert(result);
                    wsGroups.cleanup_payroll_transactions(rdpPlnCyclTermDate, pln_cyc_id, getCleanEditSuccess, getfailure);
                }
                else {
                    alert(result);
                }
            }

            function getSuccess(result) {
                if (result == "SUCCESS") {
                    validatePayrolCycle = "N";
                    var masterTable = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("PerformInsert", '');
                    validatePayrolCycle = "Y";
                }
                else {
                    alert(result);
                }
            }

            function getfailure(result) {
                alert(result);
            }

            function rgPlnPayrolCycle_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (80 > dataHeight) {
                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = (80 * 0.70) + "px";
                }
            }

            function rgPlanFlexBenefits_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (80 > dataHeight) {
                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = (80 * 0.70) + "px";
                }

                //while scrolling row click
                if ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

            }

            function rgPaidPlnTypes_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (80 > dataHeight) {
                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = (80 * 0.67) + "px";
                }
            }

            function rgPaidInelCodes_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (80 > dataHeight) {
                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = (80 * 0.67) + "px";
                }
            }

            function OnKeyPress(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rbPayrolSchedule_OnClientClicked(sender, args) {
                document.getElementById("<%=ucPlanPayrollSchedule.ClientID %>_hfPayCyId").value = document.getElementById(sender.get_id().replace("rbPayrolSchedule", "hfPlanCyCId")).value;
                ucPlanPayrollSchedule();
            }

            function rgPlanFlexBenefits_OnCommand(sender, args) {
                editedIndex = args.get_commandArgument();
                if ((args.get_commandName() == "InitInsert") || (args.get_commandName() == "Edit")) {
                    if (($find("<%= rgPaidPlnTypes.ClientID %>").get_editItems().length > 0) || ($find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Paid Plan Type Changes");
                        args.set_cancel(true);
                    }
                    else if (($find("<%= rgPaidInelCodes.ClientID %>").get_editItems().length > 0) || ($find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Paid Inel Code Changes");
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgPlanFlexBene")) {
                        args.set_cancel(true);
                    }
                    else {
                        var rcbFlexType = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbFlexType").get_value();
                        var rntbExtDosDays = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rntbExtDosDays").get_value();
                        var rntbExtSubmDays = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rntbExtSubmDays").get_value();
                        var cbDebitCrd = $telerik.findElement(sender.get_masterTableView().get_insertItem(), "cbDebitCrd");

                        if (((rntbExtDosDays > 0) && (rntbExtSubmDays <= 0)) || ((rntbExtDosDays <= 0) && (rntbExtSubmDays > 0))) {
                            args.set_cancel(true);
                            alert("Please enter both extension days");
                        }

                        else if ((cbDebitCrd.checked == true) && (rcbFlexType != "")) {
                            if (validateDebitCardFlag == "Y") {
                                args.set_cancel(true);
                                // call Named Routines validate_debit_card_interface_flag
                                wsGroups.validate_debit_card_interface_flag(rcbFlexType, ValidateDebitSuccess, ValidateDebitFailure);
                            }
                        }

                    }
                }
                if (args.get_commandName() == "Update") {
                    var flx_ben_id = $find(sender.get_id()).get_masterTableView().get_editItems()[0].getDataKeyValue("flx_ben_id");
                    var lblEditFlexType = document.getElementById(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblEditFlexType")).innerHTML;
                    var rntbExtDosDays = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rntbExtDosDays")).get_value();
                    var rntbExtSubmDays = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rntbExtSubmDays")).get_value();
                    var cbDebitCrd = document.getElementById(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "cbDebitCrd"))
                    if (((rntbExtDosDays > 0) && (rntbExtSubmDays <= 0)) || ((rntbExtDosDays <= 0) && (rntbExtSubmDays > 0))) {
                        args.set_cancel(true);
                        alert("Please enter both extension days");
                    }

                    else if ((cbDebitCrd.checked == true) && (lblEditFlexType != "")) {
                        if (validateDebitCardFlag == "Y") {
                            args.set_cancel(true);
                            // call Named Routines validate_debit_card_interface_flag
                            wsGroups.validate_debit_card_interface_flag(flx_ben_id, ValidateEditDebitSuccess, ValidateDebitFailure);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

            }

            function ValidateEditDebitSuccess(result) {
                if (result == "SUCCESS") {
                    validateDebitCardFlag = "N";
                    var masterTable = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("Update", editedIndex);
                    validateDebitCardFlag = "Y";
                }
                else {
                    alert(result);
                }
            }

            function ValidateDebitSuccess(result) {
                if (result == "SUCCESS") {
                    validateDebitCardFlag = "N";
                    var masterTable = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("PerformInsert", '');
                    validateDebitCardFlag = "Y";
                }
                else {
                    alert(result);
                }
            }

            function ValidateDebitFailure(result) {
                alert(result);
            }

            function DoNotAllowToEdit(WarMsg, chkID) {
                return false;
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function rcbPaidPlnTypes_OnClientSelectedIndexChanged(sender, eventArgs) {
                var rcbPaidPlnTypes = sender.get_id();
                var senderID = sender.get_element().id;
                var lblPlnDescItem = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(senderID.replace("rcbPaidPlnTypes", "lblEditPlanDesc")).innerHTML = lblPlnDescItem;
            }

            function rcbPaidIneCde_OnClientSelectedIndexChanged(sender, eventArgs) {
                var rcbPaidIneCde = sender.get_id();
                var senderID = sender.get_element().id;
                var lblItPaidInComm = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(senderID.replace("rcbPaidIneCde", "lblEditPaidIneComment")).innerHTML = lblItPaidInComm;
            }

            function rgPaidPlnTypes_OnCommand(sender, args) {
                if ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please add the Flex Benefit before adding the Paid Plan Type.");
                    args.set_cancel(true);
                    return false;
                }
                if ((args.get_commandName() == "InitInsert") || (args.get_commandName() == "Edit")) {
                    if (($find("<%= rgPlanFlexBenefits.ClientID %>").get_editItems().length > 0) || ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Flex Benefit Changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgPaidInelCodes_OnCommand(sender, args) {
                if ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please add the Flex Benefit before adding the Paid Inel Code.");
                    args.set_cancel(true);
                    return false;
                }
                if ((args.get_commandName() == "InitInsert") || (args.get_commandName() == "Edit")) {
                    if (($find("<%= rgPlanFlexBenefits.ClientID %>").get_editItems().length > 0) || ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Flex Benefit Changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgPlanFlexBenefits_OnRowSelecting(sender, eventArgs) {
                var rgPlanFlexBenefits = $find(sender.get_id());
                if (AllowRowSelect == "Y") {
                    if (($find("<%= rgPaidPlnTypes.ClientID %>").get_editItems().length > 0) || ($find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel the Paid Plan Type Changes");
                        rgPlanFlexBenefits.ClientSettings.EnablePostBackOnRowClick = false;
                        eventArgs.set_cancel(true);
                        AllowRowSelect = "N";
                        rgPlanFlexBenefits.get_masterTableView().get_dataItems()[FlexBenefIndex].set_selected(true);
                        AllowRowSelect = "Y"
                    }
                    else if ($find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_insertItem() != null) {
                        alert("Please save or cancel the Paid Inel Code Changes");
                        rgPlanFlexBenefits.ClientSettings.EnablePostBackOnRowClick = false;
                        eventArgs.set_cancel(true);
                        AllowRowSelect = "N";
                        rgPlanFlexBenefits.get_masterTableView().get_dataItems()[FlexBenefIndex].set_selected(true);
                        AllowRowSelect = "Y"
                    }
                }
            }
            function rgPlanFlexBenefits_OnRowClick(sender, eventArgs) {
                var rgPlanFlexBenefits = $find(sender.get_id());
                if (rgPlanFlexBenefits.get_masterTableView().get_selectedItems().length > 0) {
                    FlexBenefIndex = rgPlanFlexBenefits.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblFlexPlanContent" runat="server">
        <tr>
            <td>
                <asp:HiddenField ID="hfFlexPlanId" runat="server" Value="0" />
                <asp:HiddenField ID="hfPlanPeriod" runat="server" Value="" />
                <table id="tb1Flex" runat="server" width="100%" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgPlnPayrolCycle" runat="server" DataSourceID="edsPlanPayrolCycles"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowAutomaticInserts="true"
                                AllowAutomaticDeletes="true" AllowAutomaticUpdates="true">
                                <ValidationSettings ValidationGroup="vgFlexPlanCycle" CommandsToValidate="PerformInsert, Update"
                                    EnableModelValidation="true" />
                                <ClientSettings>
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                    <ClientEvents OnCommand="rgPlnPayrolCycle_OnCommand" OnGridCreated="rgPlnPayrolCycle_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" AllowFilteringByColumn="false" AutoGenerateColumns="False"
                                    Width="100%" EditMode="InPlace" CommandItemDisplay="Top" DataKeyNames="PLN_CYC_ID,PLN_ID"
                                    ClientDataKeyNames="pln_cyc_id,PLN_ID" DataSourceID="edsPlanPayrolCycles">
                                    <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Payroll Cycle"
                                        RefreshText="" />
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FlexPlanEditCmdColumn"
                                            InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="20px">
                                            <ItemStyle Wrap="false" VerticalAlign="Top" Width="20px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="CYCLE_TYPES.CYC_TYP_CODE" DataType="System.Int32"
                                            FilterControlAltText="Filter it.CYCLE_TYPES.CYC_TYP_CODE column" HeaderText="Cycle Type"
                                            SortExpression="it.CYCLE_TYPES.CYC_TYP_CODE" UniqueName="CYC_TYP_ID">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbCycleType" runat="server" EmptyMessage="Select" DataSourceID="edsCycleTypes"
                                                    DataTextField="CYC_TYP_CODE" DataValueField="CYC_TYP_ID" MarkFirstMatch="true"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="100px"
                                                    HighlightTemplatedItems="true" DropDownWidth="400px" SelectedValue='<%# Bind("CYC_TYP_ID") %>'
                                                    TabIndex="11">
                                                    <HeaderTemplate>
                                                        <table width="425px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblHdrCycType" runat="server" Text="Cycle Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 325px;">
                                                                    <asp:Label ID="lblHdrCycDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table width="425px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblCycleTypeCodeItem" runat="server" Text='<%#Eval("CYC_TYP_CODE")%>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 325px;">
                                                                    <asp:Label ID="lblCycleTypeDescItem" runat="server" Text='<%#Eval("DESCRIPTION")%>'
                                                                        SkinID="NoBold">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblImpCycTyp" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvCycleType" runat="server" ControlToValidate="rcbCycleType"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please select Cycle Type" ValidationGroup="vgFlexPlanCycle"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditCycleType" runat="server" SkinID="NoBold" Text='<%# Eval("CYCLE_TYPES.CYC_TYP_CODE") %>'
                                                    TabIndex="1"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblCycleType" runat="server" SkinID="NoBold" Text='<%# Eval("CYCLE_TYPES.CYC_TYP_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="45px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="45px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                            UniqueName="EFFECTIVE_DATE">
                                            <InsertItemTemplate>
                                                <telerik:RadDatePicker ID="rdpPlnCyclEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                    DateInput-ClientEvents-OnKeyPress=" OnKeyPress" DateInput-DateFormat="MM-dd-yyyy"
                                                    DateInput-TabIndex="12">
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblImpCycEffDate" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvFlexEffDate" runat="server" ControlToValidate="rdpPlnCyclEffDate"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Eff Date" ValidationGroup="vgFlexPlanCycle"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditPlnCycEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                    TabIndex="12"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblPlnCycEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="45px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="45px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DAY_OF_WEEK" FilterControlAltText="Filter DAY_OF_WEEK column"
                                            HeaderText="Day" SortExpression="DAY_OF_WEEK" UniqueName="DAY_OF_WEEK">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbDayOfWeek" runat="server" EmptyMessage="Select" ResolvedRenderMode="Classic"
                                                    AppendDataBoundItems="True" SelectedValue='<%# Bind("DAY_OF_WEEK") %>' Width="90px"
                                                    TabIndex="13" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Monday" Value="Monday" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Tuesday" Value="Tuesday" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Wednesday" Value="Wednesday" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Thursday" Value="Thursday" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Friday" Value="Friday" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditDayofWeek" runat="server" Text='<%# Eval("DAY_OF_WEEK") %>'
                                                    TabIndex="13" SkinID="NoBold"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDayofWeek" runat="server" Text='<%# Eval("DAY_OF_WEEK") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="40px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DAY_OF_MONTH" DataType="System.Int16" FilterControlAltText="Filter DAY_OF_MONTH column"
                                            HeaderText="Day 1 (Month)" SortExpression="DAY_OF_MONTH" UniqueName="DAY_OF_MONTH">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbDayOfMoth" runat="server" LabelWidth="64px" Resize="None"
                                                    MaxValue="28" MinValue="1" MaxLength="2" NumberFormat-DecimalDigits="0" NumberFormat-NegativePattern="n"
                                                    ClientEvents-OnKeyPress="OnKeyPress" NumberFormat-AllowRounding="true" ResolvedRenderMode="Classic"
                                                    Text='<%# Bind("DAY_OF_MONTH") %>' Width="30px" TabIndex="14">
                                                </telerik:RadNumericTextBox>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditDayOfMonth" runat="server" Text='<%# Eval("DAY_OF_MONTH") %>'
                                                    TabIndex="4" SkinID="NoBold"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDayOfMonth" runat="server" Text='<%# Eval("DAY_OF_MONTH") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="40px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" Width="40px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DAY_OF_MONTH_SEMI" DataType="System.Int16"
                                            FilterControlAltText="Filter DAY_OF_MONTH_SEMI column" HeaderText="Day 2 (Semi Mon)"
                                            SortExpression="DAY_OF_MONTH_SEMI" UniqueName="DAY_OF_MONTH_SEMI">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbDayOfMothSem" runat="server" LabelWidth="64px"
                                                    Resize="None" ResolvedRenderMode="Classic" Text='<%# Bind("DAY_OF_MONTH_SEMI") %>'
                                                    ClientEvents-OnKeyPress="OnKeyPress" NumberFormat-AllowRounding="true" NumberFormat-DecimalDigits="0"
                                                    TabIndex="15" NumberFormat-NegativePattern="n" Width="30px">
                                                </telerik:RadNumericTextBox>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditDayOfMonthSemi" runat="server" Text='<%# Eval("DAY_OF_MONTH_SEMI") %>'
                                                    TabIndex="15" SkinID="NoBold"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDayOfSemiMon" runat="server" Text='<%# Eval("DAY_OF_MONTH_SEMI") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="40px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" Width="40px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpPlnCyclTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                    MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-ClientEvents-OnKeyPress=" OnKeyPress"
                                                    DbSelectedDate='<%# Bind("TERMINATION_DATE")%>' DateInput-TabIndex="16" DateInput-DateFormat="MM-dd-yyyy">
                                                </telerik:RadDatePicker>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblPayTerminationDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="40px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="40px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn3 column"
                                            UniqueName="TemplateColumn3">
                                            <ItemTemplate>
                                                <telerik:RadButton ID="rbPayrolSchedule" runat="server" Text="Schedule" AutoPostBack="false"
                                                    OnClientClicked="rbPayrolSchedule_OnClientClicked" Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'>
                                                </telerik:RadButton>
                                                <asp:HiddenField ID="hfPlanCyCId" runat="server" Value='<%#Eval("PLN_CYC_ID")%>' />
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="CYCLE_TYPES.CYC_TYP_CODE"
                                            Text="Delete" UniqueName="DeleteFlexPlans" ConfirmTextFormatString="Are you sure want to delete this Payroll Cycle - {0}?">
                                            <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="10px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="10px" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsPlanPayrolCycles" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                AutoGenerateWhereClause="false" EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_PAYROLL_CYCLES"
                                Include="CYCLE_TYPES" Where="it.PLN_ID=@pln_id" OrderBy="it.EFFECTIVE_DATE DESC">
                                <InsertParameters>
                                    <asp:ControlParameter Name="PLN_ID" ControlID="hfFlexPlanId" PropertyName="Value"
                                        DefaultValue="0" DbType="Int32" />
                                </InsertParameters>
                                <WhereParameters>
                                    <asp:ControlParameter Name="pln_id" ControlID="hfFlexPlanId" PropertyName="Value"
                                        DefaultValue="0" DbType="Int32" />
                                </WhereParameters>
                            </asp:EntityDataSource>
                            <asp:EntityDataSource ID="edsCycleTypes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableFlattening="False" EntitySetName="CYCLE_TYPES"
                                Select="it.[CYC_TYP_ID], it.[CYC_TYP_CODE], it.[DESCRIPTION]">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
                <table id="tb1PlanFlex" runat="server" width="100%" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgPlanFlexBenefits" runat="server" DataSourceID="edsPlanFlexBenefit"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowAutomaticDeletes="True"
                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AutoGenerateColumns="false">
                                <ValidationSettings ValidationGroup="vgPlanFlexBene" CommandsToValidate="PerformInsert, Update"
                                    EnableModelValidation="true" />
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="150px" />
                                    <ClientEvents OnGridCreated="rgPlanFlexBenefits_OnGridCreated" OnCommand="rgPlanFlexBenefits_OnCommand"
                                        OnRowSelecting="rgPlanFlexBenefits_OnRowSelecting" OnRowClick="rgPlanFlexBenefits_OnRowClick" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_FLX_BEN_ID" ClientDataKeyNames="flx_ben_id"
                                    DataSourceID="edsPlanFlexBenefit" Width="100%" CommandItemDisplay="Top" EditMode="InPlace">
                                    <CommandItemSettings AddNewRecordText="Add Flex Benefit" RefreshText="" />
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FlexBeneEditCmdColumn"
                                            InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center">
                                            <HeaderStyle Width="50px" Wrap="false" />
                                            <ItemStyle Wrap="false" VerticalAlign="Top" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" DataType="System.Int32"
                                            FilterControlAltText="Filter FLEX_BENEFIT_TYPES.FLX_BEN_TYPE column" HeaderText="Flex Type"
                                            SortExpression="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" UniqueName="FLX_BEN_ID">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbFlexType" runat="server" EmptyMessage="Select" DataSourceID="edsFlexBeneTypes"
                                                    DataTextField="FLX_BEN_TYPE" DataValueField="FLX_BEN_ID" AppendDataBoundItems="true"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" AutoPostBack="false"
                                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Width="100px" DropDownWidth="400px"
                                                    TabIndex="21" SelectedValue='<%# Bind("FLX_BEN_ID") %>'>
                                                    <HeaderTemplate>
                                                        <table width="425px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblHdrFlxType" runat="server" Text="Flex Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 325px;">
                                                                    <asp:Label ID="lblHdrFlxDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table width="425px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblFlxTypItem" runat="server" Text='<%#Eval("FLX_BEN_TYPE")%>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 325px;">
                                                                    <asp:Label ID="lblFlxDescItem" runat="server" Text='<%#Eval("DESCRIPTION")%>' SkinID="NoBold">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblFlxTyp" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                <br>
                                                <asp:RequiredFieldValidator ID="rfvFlexType" runat="server" ControlToValidate="rcbFlexType"
                                                    ForeColor="Red" ValidationGroup="vgPlanFlexBene" ErrorMessage="Please select Flex Type"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblEditFlexType" runat="server" SkinID="NoBold" TabIndex="1" Text='<%# Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblFlexType" runat="server" SkinID="NoBold" Text='<%#Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="130px"
                                                Wrap="false" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="130px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MAX_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter MAX_AMOUNT column"
                                            HeaderText="Max Amount" SortExpression="MAX_AMOUNT" UniqueName="MAX_AMOUNT">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbMaxAmt" runat="server" LabelWidth="64px" MaxLength="12"
                                                    NumberFormat-DecimalDigits="2" Text='<%# Bind("MAX_AMOUNT") %>' Width="50px"
                                                    TabIndex="22">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblMaxAmount" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvMaxAmount" runat="server" ControlToValidate="rntbMaxAmt"
                                                    Display="Dynamic" ErrorMessage="Please enter Max Amount" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMaxAmt" runat="server" Text='<%#string.Format("{0:n2}", Eval("MAX_AMOUNT")) %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="90px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="90px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MAX_UNIT" FilterControlAltText="Filter MAX_UNIT column"
                                            HeaderText="Max Unit" SortExpression="MAX_UNIT" UniqueName="MAX_UNIT">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbMaxUnit" runat="server" Width="90px" TabIndex="23" SelectedValue='<%# Bind("MAX_UNIT") %>'
                                                    MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Annual" Value="ANNUAL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Half-Yearly" Value="HALF-YEARLY" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Quarterly" Value="QUARTERLY" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Monthly" Value="MONTHLY" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblMaxUnit" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvMaxUnit" runat="server" ControlToValidate="rcbMaxUnit"
                                                    Display="Dynamic" ErrorMessage="Please enter Max Unit" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblMaxUnit" runat="server" Text='<%# IIF(EVAL("MAX_UNIT")="ANNUAL","Annual",IIF(EVAL("MAX_UNIT")="HALF-YEARLY","Half-Yearly",IIF(EVAL("MAX_UNIT")="QUARTERLY","Quarterly","Monthly"))) %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                Wrap="false" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="RECONCILE_METHOD" FilterControlAltText="Filter RECONCILE_METHOD column"
                                            HeaderText="Reconcile Method" SortExpression="RECONCILE_METHOD" UniqueName="RECONCILE_METHOD">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbRecMethod" runat="server" SelectedValue='<%# Bind("RECONCILE_METHOD") %>'
                                                    Width="120px" TabIndex="24" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Contribution" Value="CONTRIBUTION" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Check_Register" Value="CHECK_REGISTER" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblRecMethod" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvRecMethod" runat="server" ControlToValidate="rcbRecMethod"
                                                    Display="Dynamic" ErrorMessage="Please select Reconcile Method" ForeColor="Red"
                                                    ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblReconMeth" runat="server" Text='<%# IIF(EVAL("RECONCILE_METHOD")="CONTRIBUTION","Contribution","Check_Register") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="140px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="140px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FLEX_INTEGRATION_FLAG" FilterControlAltText="Filter FLEX_INTEGRATION_FLAG column"
                                            HeaderText="Flex Integration?" SortExpression="FLEX_INTEGRATION_FLAG" UniqueName="FLEX_INTEGRATION_FLAG">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbFlexIntFlag" runat="server" Checked='<%# IIF(Eval("FLEX_INTEGRATION_FLAG")="Y","True","False") %>'
                                                    TabIndex="25" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbFlexIntFlag" runat="server" TabIndex="25" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbFlexIntFlag" runat="server" Checked='<%# IIF(Eval("FLEX_INTEGRATION_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AUTO_CONTRIBUTION_FLAG" FilterControlAltText="Filter AUTO_CONTRIBUTION_FLAG column"
                                            HeaderText="Auto Contribution?" SortExpression="AUTO_CONTRIBUTION_FLAG" UniqueName="AUTO_CONTRIBUTION_FLAG">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAlwContriFlg" runat="server" Checked='<%# IIF(Eval("AUTO_CONTRIBUTION_FLAG")="Y","True","False") %>'
                                                    TabIndex="26" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAlwContriFlg" runat="server" Checked="true" TabIndex="26" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAlwContriFlg" runat="server" Checked='<%# IIF(Eval("AUTO_CONTRIBUTION_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ALLOW_OVERDRAFT_FLAG" FilterControlAltText="Filter ALLOW_OVERDRAFT_FLAG column"
                                            HeaderText="Allow OverDraft?" SortExpression="ALLOW_OVERDRAFT_FLAG" UniqueName="ALLOW_OVERDRAFT_FLAG">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAlwOverdrFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_OVERDRAFT_FLAG")="Y","True","False") %>'
                                                    TabIndex="27" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAlwOverdrFlg" runat="server" TabIndex="27" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAlwOverdrFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_OVERDRAFT_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ALLOW_ROLLOVER_FLAG" FilterControlAltText="Filter ALLOW_ROLLOVER_FLAG column"
                                            HeaderText="Allow Rollover?" SortExpression="ALLOW_ROLLOVER_FLAG" UniqueName="ALLOW_ROLLOVER_FLAG">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAlwRollFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_ROLLOVER_FLAG")="Y","True","False") %>'
                                                    TabIndex="28" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAlwRollFlg" runat="server" TabIndex="28" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAlwRollFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_ROLLOVER_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ALLOW_DIFF_CYCLE_TYPE_FLAG" FilterControlAltText="Filter ALLOW_DIFF_CYCLE_TYPE_FLAG column"
                                            HeaderText="Allow Diff Cycle?" SortExpression="ALLOW_DIFF_CYCLE_TYPE_FLAG" UniqueName="ALLOW_DIFF_CYCLE_TYPE_FLAG">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbAlwDiffFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_DIFF_CYCLE_TYPE_FLAG")="Y","True","False") %>'
                                                    TabIndex="29" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbAlwDiffFlg" runat="server" Checked="true" TabIndex="29" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbAlwDiffFlg" runat="server" Checked='<%# IIF(Eval("ALLOW_DIFF_CYCLE_TYPE_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DEBIT_CARD_INTERFACE_FLAG" FilterControlAltText="Filter DEBIT_CARD_INTERFACE_FLAG column"
                                            HeaderText="Debit Card Interface?" SortExpression="DEBIT_CARD_INTERFACE_FLAG"
                                            UniqueName="DebitCardInterface">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbDebitCrd" runat="server" Checked='<%# IIF(Eval("DEBIT_CARD_INTERFACE_FLAG")="Y","True","False") %>'
                                                    TabIndex="30" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbDebitCrd" runat="server" TabIndex="30" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbDebitCrd" runat="server" Checked='<%# IIF(Eval("DEBIT_CARD_INTERFACE_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="145px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="145px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EXT_DOS_DAYS" DataType="System.Int16" FilterControlAltText="Filter EXT_DOS_DAYS column"
                                            HeaderText="Ext DOS Days" SortExpression="EXT_DOS_DAYS" UniqueName="EXT_DOS_DAYS">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbExtDosDays" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                    Text='<%# Bind("EXT_DOS_DAYS") %>' Width="40px" TabIndex="31">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblExtDosDays" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvExtDosDays" runat="server" ControlToValidate="rntbExtDosDays"
                                                    Display="Dynamic" ErrorMessage="Please enter Ext DOS Days" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblExtDosDays" runat="server" Text='<%# Eval("EXT_DOS_DAYS") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EXT_SUBMISSION_DAYS" DataType="System.Int16"
                                            FilterControlAltText="Filter EXT_SUBMISSION_DAYS column" HeaderText="Ext Submission Days"
                                            SortExpression="EXT_SUBMISSION_DAYS" UniqueName="EXT_SUBMISSION_DAYS">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbExtSubmDays" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                    Text='<%# Bind("EXT_SUBMISSION_DAYS") %>' Width="40px" TabIndex="32">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblExtSubmDays" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvExtSubmDays" runat="server" ControlToValidate="rntbExtSubmDays"
                                                    Display="Dynamic" ErrorMessage="Please enter Ext Submission Days" ForeColor="Red"
                                                    ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblExtSunmDays" runat="server" Text='<%# Eval("EXT_SUBMISSION_DAYS") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="150px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" Width="150px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PROCESS_ORDER" DataType="System.Int16" FilterControlAltText="Filter PROCESS_ORDER column"
                                            HeaderText="Order" SortExpression="PROCESS_ORDER" UniqueName="PROCESS_ORDER">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbPrcsOrder" runat="server" MaxLength="1" NumberFormat-DecimalDigits="0"
                                                    Text='<%# Bind("PROCESS_ORDER") %>' Width="30px" TabIndex="33">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblPrcsOrder" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvPrcsOrder" runat="server" ControlToValidate="rntbPrcsOrder"
                                                    Display="Dynamic" ErrorMessage="Please enter Order" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblProceOrder" runat="server" Text='<%# Eval("PROCESS_ORDER") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ACCEPT_ASSIGNMENT" FilterControlAltText="Filter ACCEPT_ASSIGNMENT column"
                                            HeaderText="Assignment" SortExpression="ACCEPT_ASSIGNMENT" UniqueName="ACCEPT_ASSIGNMENT">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbAccAssign" runat="server" SelectedValue='<%# Bind("ACCEPT_ASSIGNMENT") %>'
                                                    Width="90px" TabIndex="34" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="EMPLOYEE" Value="D" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="PROVIDER" Value="A" />
                                                        <telerik:RadComboBoxItem runat="server" Text="ORIGINAL" Value="O" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblAccAssign" runat="server" Text="*" SkinID="clserror">
                                                </asp:Label>
                                                <br>
                                                <asp:RequiredFieldValidator ID="rfvAccAssign" runat="server" ControlToValidate="rcbAccAssign"
                                                    Display="Dynamic" ErrorMessage="Please select Assignment" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAccAssign" runat="server" Text='<%# IIF(EVAL("ACCEPT_ASSIGNMENT")="D","EMPLOYEE",IIF(EVAL("ACCEPT_ASSIGNMENT")="A","PROVIDER","ORIGINAL")) %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                Width="110px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="110px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                            ConfirmTextFields="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" UniqueName="DeleteFlexBenefPlans"
                                            ConfirmTextFormatString="Are you sure want to delete this Flex Benefit - {0}?">
                                            <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="30px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="30px" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsPlanFlexBenefit" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_FLEX_BENEFITS" Include="FLEX_BENEFIT_TYPES"
                                Where="it.PLN_ID=@pln_id" OrderBy="it.FLEX_BENEFIT_TYPES.FLX_BEN_TYPE">
                                <InsertParameters>
                                    <asp:ControlParameter Name="PLN_ID" ControlID="hfFlexPlanId" PropertyName="Value"
                                        DefaultValue="0" DbType="Int32" />
                                    <asp:Parameter Name="FLEX_INTEGRATION_FLAG" DbType="String" />
                                    <asp:Parameter Name="AUTO_CONTRIBUTION_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_OVERDRAFT_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_ROLLOVER_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_DIFF_CYCLE_TYPE_FLAG" DbType="String" />
                                    <asp:Parameter Name="DEBIT_CARD_INTERFACE_FLAG" DbType="String" />
                                    <asp:Parameter Name="CREDIT_CARD_PAYMENT_FLAG" DbType="String" DefaultValue="N" />
                                </InsertParameters>
                                <UpdateParameters>
                                    <asp:Parameter Name="FLEX_INTEGRATION_FLAG" DbType="String" />
                                    <asp:Parameter Name="AUTO_CONTRIBUTION_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_OVERDRAFT_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_ROLLOVER_FLAG" DbType="String" />
                                    <asp:Parameter Name="ALLOW_DIFF_CYCLE_TYPE_FLAG" DbType="String" />
                                    <asp:Parameter Name="DEBIT_CARD_INTERFACE_FLAG" DbType="String" />
                                    <asp:Parameter Name="CREDIT_CARD_PAYMENT_FLAG" DbType="String" DefaultValue="N" />
                                </UpdateParameters>
                                <WhereParameters>
                                    <asp:ControlParameter Name="pln_id" ControlID="hfFlexPlanId" PropertyName="Value"
                                        DbType="Int32" DefaultValue="0" />
                                </WhereParameters>
                            </asp:EntityDataSource>
                            <asp:EntityDataSource ID="edsFlexBeneTypes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_BENEFIT_TYPES">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
                <table id="tb1PlanClaimInfo" runat="server" width="100%">
                    <tr>
                        <td valign="top">
                            <telerik:RadDataForm ID="rdfPlanClaimInfo" runat="server" DataKeyNames="PLN_CLM_INFO_ID"
                                DataSourceCount="0" ResolvedRenderMode="Classic" DataSourceID="edsPlanClaimInfo">
                                <ItemTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" height="20px" style="padding-left: 10px">
                                                <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                                            </td>
                                            <td valign="top" style="padding-left: 9px">
                                                <telerik:RadTextBox ID="rtbBank" runat="server" ReadOnly="true" Text='<%# Bind("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                    Width="90px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top" align="left" style="padding-left: 10px">
                                                <asp:Label ID="lblManualChk" runat="server" Text="Manual Checks"></asp:Label>
                                            </td>
                                            <td valign="top" width="50px" style="padding-left: 5px">
                                                <telerik:RadTextBox ID="rtbManualCkh" runat="server" Text='<%# Bind("FLEX_MANUAL_PAY_TYPE") %>'
                                                    Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top" align="left" style="padding-left: 12px">
                                                <asp:Label ID="lblDebitCard" runat="server" Text="Debit Card"></asp:Label>
                                            </td>
                                            <td valign="top" style="padding-left: 5px" width="50px">
                                                <telerik:RadTextBox ID="rtbDebitCard" runat="server" Text='<%# Bind("FLEX_DEBIT_PAY_TYPE") %>'
                                                    Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </ItemTemplate>
                                <EmptyDataTemplate>
                                    <table>
                                        <tr>
                                            <td>
                                                <table>
                                                    <tr>
                                                        <td valign="top" align="left" height="20px" style="padding-left: 10px">
                                                            <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="padding-left: 9px">
                                                            <telerik:RadTextBox ID="rtbBank" runat="server" ReadOnly="true" Width="90px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top" align="left" style="padding-left: 10px">
                                                            <asp:Label ID="lblManualChk" runat="server" Text="Manual Checks"></asp:Label>
                                                        </td>
                                                        <td valign="top" width="50px" style="padding-left: 5px">
                                                            <telerik:RadTextBox ID="rtbManualCkh" runat="server" ReadOnly="true" Width="90px"
                                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top" align="left" style="padding-left: 12px">
                                                            <asp:Label ID="lblDebitCard" runat="server" Text="Debit Card"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="padding-left: 5px" width="50px">
                                                            <telerik:RadTextBox ID="rtbDebitCard" runat="server" ReadOnly="true" Width="90px"
                                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </EmptyDataTemplate>
                            </telerik:RadDataForm>
                            <asp:EntityDataSource ID="edsPlanClaimInfo" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_CLAIM_INFO" Include="BANK_ACCOUNTS"
                                Where="it.PLN_ID=@pln_id">
                                <WhereParameters>
                                    <asp:ControlParameter Name="pln_id" ControlID="hfFlexPlanId" PropertyName="Value"
                                        DbType="Int32" />
                                </WhereParameters>
                            </asp:EntityDataSource>
                            <asp:EntityDataSource ID="edsBankAccounts" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                EnableInsert="True" EnableUpdate="True" EntitySetName="BANK_ACCOUNTS">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
                <table>
                    <tr>
                        <td width="60%" valign="top">
                            <table id="tb1PaidPlan" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td valign="top">
                                        <telerik:RadGrid ID="rgPaidPlnTypes" runat="server" DataSourceID="edsFlexBenefitPlanTypes"
                                            GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                                            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="100%">
                                            <ValidationSettings ValidationGroup="vgPaidPlnTypes" CommandsToValidate="PerformInsert, Update"
                                                EnableModelValidation="true" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="2" />
                                                <ClientEvents OnGridCreated="rgPaidPlnTypes_OnGridCreated" OnCommand="rgPaidPlnTypes_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="FLX_BEN_TYP_ID" DataSourceID="edsFlexBenefitPlanTypes"
                                                Width="100%" EditMode="InPlace" CommandItemDisplay="Top">
                                                <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Paid Plan Type"
                                                    RefreshText="" />
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPaidPlansTypes"
                                                        InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                                        <ItemStyle Wrap="false" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Plan Types" ItemStyle-VerticalAlign="Top"
                                                        FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column" SortExpression="PLAN_TYPES.PLN_TYP_CODE"
                                                        DataField="PLAN_TYPES.PLN_TYP_CODE" UniqueName="PLAN_TYPES.PLN_TYP_CODE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPaidPlnTypes" SkinID="NoBold" runat="server" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>' />
                                                        </ItemTemplate>
                                                        <InsertItemTemplate>
                                                            <telerik:RadComboBox runat="server" ID="rcbPaidPlnTypes" DataSourceID="edsPlanTypes"
                                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" DataTextField="PLN_TYP_CODE"
                                                                Filter="StartsWith" Width="90px" DataValueField="PLN_TYP_ID" TabIndex="41" AutoPostBack="false"
                                                                SelectedValue='<%# Bind("PLN_TYP_ID") %>' DropDownWidth="550px" HighlightTemplatedItems="true"
                                                                MarkFirstMatch="true" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbPaidPlnTypes_OnClientSelectedIndexChanged"
                                                                AppendDataBoundItems="true">
                                                                <HeaderTemplate>
                                                                    <table width="550px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblHdrPlnType" runat="server" Text="Code"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table width="425px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblPlnTypItem" runat="server" Text='<%#Eval("PLN_TYP_CODE")%>' SkinID="NoBold"></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblPlnDescItem" runat="server" Text='<%#Eval("DESCRIPTION")%>' SkinID="NoBold">
                                                                                </asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblPaidPln" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvPaidPlanTyp" runat="server" ControlToValidate="rcbPaidPlnTypes"
                                                                ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="vgPaidPlnTypes"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditPlanType" runat="server" SkinID="NoBold" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>'
                                                                TabIndex="1"></asp:Label>
                                                        </EditItemTemplate>
                                                        <HeaderStyle VerticalAlign="Top" Wrap="true" Width="180px" Font-Bold="true" HorizontalAlign="Center" />
                                                        <ItemStyle HorizontalAlign="Left" Wrap="false" Width="180px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                        <InsertItemTemplate>
                                                            <asp:Label ID="lblEditPlanDesc" runat="server" SkinID="NoBold" TabIndex="42"></asp:Label>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditPlanDesc" runat="server" SkinID="NoBold" TabIndex="42" Text='<%# Eval("PLAN_TYPES.DESCRIPTION") %>'></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPlanDescription" runat="server" Text='<%# Eval("PLAN_TYPES.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="300px" />
                                                        <ItemStyle Wrap="false" HorizontalAlign="Left" Width="300px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ALLOW_DEDUCTIBLE" FilterControlAltText="Filter ALLOW_DEDUCTIBLE column"
                                                        HeaderText="Ded?" SortExpression="ALLOW_DEDUCTIBLE" UniqueName="ALLOW_DEDUCTIBLE">
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="cbAllowDeductible" runat="server" Checked='<%# IIF(Eval("ALLOW_DEDUCTIBLE")="Y","True","False") %>'
                                                                TabIndex="43" />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="cbAllowDeductible" runat="server" Checked="true" TabIndex="43" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbAllowDeductible" runat="server" Checked='<%# IIF(Eval("ALLOW_DEDUCTIBLE")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                            Width="80px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="80px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ALLOW_COPAY" FilterControlAltText="Filter ALLOW_COPAY column"
                                                        HeaderText="Copay?" SortExpression="ALLOW_COPAY" UniqueName="ALLOW_COPAY">
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="cbAllowCopay" runat="server" Checked='<%# IIF(Eval("ALLOW_COPAY")="Y","True","False") %>'
                                                                TabIndex="44" />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="cbAllowCopay" runat="server" Checked="true" TabIndex="44" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbAllowCopay" runat="server" Checked='<%# IIF(Eval("ALLOW_COPAY")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                            Width="80px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="80px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="PLAN_TYPES.PLN_TYP_CODE"
                                                        Text="Delete" UniqueName="DeletePaidPlansTypes" ConfirmTextFormatString="Are you sure want to delete this Paid Plan Type - {0}?">
                                                        <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="20px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsFlexBenefitPlanTypes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                            DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_BENEFIT_PLAN_TYPES"
                                            Include="PLAN_TYPES" Where="it.PLN_FLX_BEN_ID=@PLN_FLX_BEN_ID">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgPlanFlexBenefits" DbType="Int32" Name="PLN_FLX_BEN_ID"
                                                    PropertyName="SelectedValue" />
                                                <asp:Parameter Name="ALLOW_DEDUCTIBLE" DbType="String" />
                                                <asp:Parameter Name="ALLOW_COPAY" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="ALLOW_DEDUCTIBLE" DbType="String" />
                                                <asp:Parameter Name="ALLOW_COPAY" DbType="String" />
                                            </UpdateParameters>
                                            <WhereParameters>
                                                <asp:ControlParameter ControlID="rgPlanFlexBenefits" DbType="Int32" Name="PLN_FLX_BEN_ID"
                                                    PropertyName="SelectedValue" DefaultValue="0" />
                                            </WhereParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsPlanTypes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                            DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE"
                                            Where="it.pln_typ_code <> 'FLEX'">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td width="40%" valign="top">
                            <table id="tb1PaidPlanInel" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPaidInelCodes" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            Width="100%" AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                                            DataSourceID="edsFlexPayableInelCodes">
                                            <ValidationSettings ValidationGroup="vgPaidInelCodes" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="2" />
                                                <ClientEvents OnGridCreated="rgPaidInelCodes_OnGridCreated" OnCommand="rgPaidInelCodes_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" AllowFilteringByColumn="false" AutoGenerateColumns="False"
                                                DataSourceID="edsFlexPayableInelCodes" Width="100%" EditMode="InPlace" CommandItemDisplay="Top"
                                                DataKeyNames="FLX_INE_ID">
                                                <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Paid Inel Code"
                                                    RefreshText="" />
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPaidInelCodes"
                                                        InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="50px">
                                                        <ItemStyle Wrap="false" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="INE_CODE" FilterControlAltText="Filter INE_CODE column"
                                                        HeaderText="Inel Code" SortExpression="INE_CODE" UniqueName="INE_CODE" FilterControlWidth="100px">
                                                        <InsertItemTemplate>
                                                            <telerik:RadComboBox ID="rcbPaidIneCde" runat="server" AppendDataBoundItems="true"
                                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="90px" HighlightTemplatedItems="true"
                                                                AutoPostBack="false" DataSourceID="edsIneligibleCodes" MarkFirstMatch="true"
                                                                OnClientSelectedIndexChanged="rcbPaidIneCde_OnClientSelectedIndexChanged" DropDownWidth="550px"
                                                                DataTextField="INE_CODE" DataValueField="INE_ID" TabIndex="51" EmptyMessage="Select"
                                                                SelectedValue='<%# Bind("INE_ID")%>' Filter="StartsWith">
                                                                <HeaderTemplate>
                                                                    <table width="550px">
                                                                        <tr>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblPaidInCde" runat="server" Text="Code"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 100px;">
                                                                                <asp:Label ID="lblPaidInComm" runat="server" Text="Comment">
                                                                                </asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 100px;">
                                                                                <asp:Label ID="lblItPaidInCde" runat="server" Text='<%#Eval("INE_CODE")%>' SkinID="NoBold"></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblItPaidInComm" runat="server" Text='<%#Eval("INE_COMMENT")%>' SkinID="NoBold">
                                                                                </asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </ItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblReqPaidIneCde" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvPaidIneCde" runat="server" ControlToValidate="rcbPaidIneCde"
                                                                ForeColor="Red" ValidationGroup="vgPaidInelCodes" ErrorMessage="Please select Inel Code"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditIneCode" runat="server" SkinID="NoBold" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPaidIneCode" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INE_COMMENT" FilterControlAltText="Filter INE_COMMENT column"
                                                        HeaderText="Comment" SortExpression="INE_COMMENT" UniqueName="INE_COMMENT">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEditPaidIneComment" runat="server" SkinID="NoBold" TabIndex="52"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPaidInelComment" runat="server" SkinID="NoBold" Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" Wrap="false" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="250px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="INELIGIBLE_CODES.INE_CODE"
                                                        Text="Delete" UniqueName="DeletePaidInelCodes" ConfirmTextFormatString="Are you sure want to delete this Paid Inel Code - {0}?">
                                                        <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="20px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsFlexPayableInelCodes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                            DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="FLEX_PAYABLE_INEL_CODES"
                                            Include="INELIGIBLE_CODES" Where="it.PLN_FLX_BEN_ID=@PLN_FLX_BEN_ID">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgPlanFlexBenefits" DbType="Int32" Name="PLN_FLX_BEN_ID"
                                                    PropertyName="SelectedValue" />
                                            </InsertParameters>
                                            <WhereParameters>
                                                <asp:ControlParameter ControlID="rgPlanFlexBenefits" DbType="Int32" Name="PLN_FLX_BEN_ID"
                                                    PropertyName="SelectedValue" DefaultValue="0" />
                                            </WhereParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsIneligibleCodes" runat="server" ConnectionString="name=ucFlexPlanEntities"
                                            DefaultContainerName="ucFlexPlanEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="INELIGIBLE_CODES" OrderBy="it.INE_CODE">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</div>
<telerik:RadAjaxLoadingPanel ID="ralpFlex" runat="server">
</telerik:RadAjaxLoadingPanel>
<UC:ucPlanPayrollSchedule ID="ucPlanPayrollSchedule" runat="server" />
