<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFlexPlanParticipants.ascx.vb"
    Inherits="Tools_ucFlexPlanParticipants" %>
<telerik:RadScriptBlock ID="rsbPlanPartFlex" runat="server">
    <script type="text/javascript" language="javascript">
        var FlxValFLag = "Y";
        var FlxConFlag = "Y";
        var editedIndex;
        function rwFlex_OnClientShow(sender, args) {
            ResizeWindow
            rgFlex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
            rgparticipant_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');
        }

        function ResizeWindow() {
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
                browserWinWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
                browserWinWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
                browserWinWidth = document.body.clientWidth;
            }

            rgFlex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
        }

        function rgFlex_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;

            if (200 > dataHeight) {
                scrollArea.style.height = dataHeight + 25 + "px";
            }
            else {
                scrollArea.style.height = (200 * 0.67) + "px";
            }

            if ($find("<%= ralpFlex.ClientID %>") != null) {
                $find("<%= ralpFlex.ClientID %>").hide("<%= rgFlex.ClientID %>");
            }

        }

        function rgparticipant_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;

            if (200 > dataHeight) {
                scrollArea.style.height = dataHeight + 25 + "px";
            }
            else {
                scrollArea.style.height = "200px";
            }

            if ($find("<%= ralpFlex.ClientID %>") != null) {
                $find("<%= ralpFlex.ClientID %>").hide("<%= rgparticipant.ClientID %>");
            }

        }


        function rgparticipant_OnCommand(sender, args) {
            ResizeWindow();
            if ($find("<%= ralpFlex.ClientID %>") != null) {
                $find("<%= ralpFlex.ClientID %>").show("<%= rgparticipant.ClientID %>");
            }

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgParticipant")) {
                    $find("<%= ralpFlex.ClientID %>").hide("<%= rgparticipant.ClientID %>");
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
        }


        function rtsFlex_OnClientTabSelected(sender, args) {
            ResizeWindow();

            if (sender.findTabByText("Contributions").get_selected()) {
                rgFlex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
            }
            if (sender.findTabByText("Contribution Accruals").get_selected()) {
                rgparticipant_OnGridCreated($find("<%= rgparticipant.ClientID %>"), '');

            }

        }

        function rgFlex_OnCommand(sender, args) {
            rgFlex_OnGridCreated($find("<%= rgFlex.ClientID %>"), '');
            ResizeWindow;
            var rgFlex = $find(sender.get_id());
            editedIndex = args.get_commandArgument();
            var PlnprtTermDate, FlxTermDate, OldAmount, remarks;
            EmpRowIndex = sender.get_masterTableView().get_editItems()[0];

            var PlnTermDate = document.getElementById("<%= hfPlanTermDate.ClientID %>").value

            var PlnEffDate = document.getElementById("<%= hfPlanEffDate.ClientID %>").value
            PlnprtTermDate = document.getElementById("<%= hfPlnPartTermDate.ClientID %>").value
            var PlnprtEffDate = document.getElementById("<%= hfPlnPartEffDate.ClientID %>").value

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgflex")) {
                    Page_BlockSubmit = false;
                    return false;
                }
                else {
                    if ($find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rdpFlexTermDate")).get_selectedDate() == null) {
                        FlxTermDate = ""
                    }
                    else {
                        FlxTermDate = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rdpFlexTermDate")).get_selectedDate();
                    }

                    var FlxEffDate = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rdpFlexEffDate")).get_selectedDate();

                    var Amount = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbAmount")).get_value();
                    remarks = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbRemarks")).get_value();
                    var Pln_prt_id = document.getElementById("<%= hfFlexPlanPartId.ClientID %>").value;
                    var FlxBenId = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbFlexType")).get_value();

                    if (FlxValFLag == "Y") {
                        if ((FlxTermDate != null) && (FlxTermDate != "")) {
                            if (remarks == "") {
                                alert("Please enter a remark as to why this record is terminated");
                                args.set_cancel(true);
                            }
                            else {
                                args.set_cancel(true);
                                alert("You have terminated this contribution.  Any contributions made on or after this date will be deleted from the system when you save");
                                wsBackStage.contribution_validate_date(new Date(PlnEffDate).format("MM-dd-yyyy"), PlnTermDate, new Date(PlnprtEffDate).format("MM-dd-yyyy"), PlnprtTermDate, new Date(FlxEffDate).format("MM-dd-yyyy"), FlxTermDate, contribution_validate_dateSuccess, contribution_validate_dateFailure);
                            }
                        }
                        else {
                            args.set_cancel(true);
                            wsBackStage.contribution_validate_date(new Date(PlnEffDate).format("MM-dd-yyyy"), PlnTermDate, new Date(PlnprtEffDate).format("MM-dd-yyyy"), PlnprtTermDate, FlxEffDate.format("MM-dd-yyyy"), FlxTermDate, contribution_validate_dateSuccess, contribution_validate_dateFailure);
                        }
                    }



                    function contribution_validate_dateSuccess(result) {
                        if (result == "SUCCESS") {
                            wsBackStage.validate_contribution_amount(Pln_prt_id, Amount, FlxBenId, validate_contribution_amountSuccess, validate_contribution_amountFaliure)

                        }
                        else {
                            alert(result);
                            args.set_cancel(true);
                        }
                    }

                    function contribution_validate_dateFailure(result) {
                        alert(result.get_message());
                        args.set_cancel(true);
                    }

                    function validate_contribution_amountSuccess(result) {
                        if (result == "SUCCESS") {
                            FlxValFLag = "N";
                            rgFlex.get_masterTableView().fireCommand("PerformInsert", "");
                            FlxValFLag = "Y";
                        }
                        else {
                            alert(result);
                            args.set_cancel(true);
                        }
                    }
                    function validate_contribution_amountFaliure(result) {
                        alert(result.get_message());
                        args.set_cancel(true);
                    }

                    if (FlxValFLag == "N") {
                        if ($find("<%= ralpFlex.ClientID %>") != null) {
                            $find("<%= ralpFlex.ClientID %>").show("<%= rgFlex.ClientID %>");
                        }
                    }
                }
            }
            else if (args.get_commandName() == "Update") {
                FlexRowIndex = sender.get_masterTableView().get_editItems()[0];
                var FlxTermDate
                var DtAmount = rgFlex.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AMOUNT");
                var OldFlxEffDate = rgFlex.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EFFECTIVE_DATE");
                var OldFlxTermDate = rgFlex.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TERMINATION_DATE");
                document.getElementById("<%= hfOldAmount.ClientID %>").value = DtAmount;
                document.getElementById("<%= hfoldFlxTermDate.ClientID %>").value = OldFlxTermDate;
                document.getElementById("<%= hfoldFlxEffDate.ClientID %>").value = OldFlxEffDate;
                var RtbAmount = $find(rgFlex.get_masterTableView().getCellByColumnUniqueName(FlexRowIndex, "AMOUNT").children[0].id.replace("_wrapper", "")).get_value();
                var remarks = $find(rgFlex.get_masterTableView().getCellByColumnUniqueName(FlexRowIndex, "REMARKS").children[0].id.replace("_wrapper", "")).get_value();

                var FlxEffDate = $find(rgFlex.get_masterTableView().getCellByColumnUniqueName(FlexRowIndex, "EFFECTIVE_DATE").children[0].id.replace("_wrapper", "")).get_selectedDate();
                if ($find(rgFlex.get_masterTableView().getCellByColumnUniqueName(FlexRowIndex, "TERMINATION_DATE").children[0].id.replace("_wrapper", "")).get_selectedDate() != null) {
                    FlxTermDate = $find(rgFlex.get_masterTableView().getCellByColumnUniqueName(FlexRowIndex, "TERMINATION_DATE").children[0].id.replace("_wrapper", "")).get_selectedDate()
                }
                else {
                    FlxTermDate = ""
                }
                var Pln_prt_id = document.getElementById("<%= hfFlexPlanPartId.ClientID %>").value;
                var FlxBenId = rgFlex.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("FLX_BEN_ID");

                if (FlxValFLag == "Y") {
                    args.set_cancel(true);
                    if ((FlxTermDate != null) && (FlxTermDate != "")) {

                        if ((remarks == "")) {
                            args.set_cancel(true);

                            alert("Please enter a remark as to why this record is terminated");
                        }
                        else {
                            args.set_cancel(true);
                            alert("You have terminated this contribution.  Any contributions made on or after this date will be deleted from the system when you save");
                            wsBackStage.contribution_validate_date(new Date(PlnEffDate).format("MM-dd-yyyy"), PlnTermDate, new Date(PlnprtEffDate).format("MM-dd-yyyy"), PlnprtTermDate, FlxEffDate.format("MM-dd-yyyy"), FlxTermDate.format("MM-dd-yyyy"), contribution_validate_dateEditSuccess, contribution_validate_dateEditFailure);
                        }
                    }
                    else {
                        args.set_cancel(true);
                        wsBackStage.contribution_validate_date(new Date(PlnEffDate).format("MM-dd-yyyy"), PlnTermDate, new Date(PlnprtEffDate).format("MM-dd-yyyy"), PlnprtTermDate, FlxEffDate.format("MM-dd-yyyy"), FlxTermDate, contribution_validate_dateEditSuccess, contribution_validate_dateEditFailure);
                    }
                }

                function contribution_validate_dateEditSuccess(result) {
                    if (result == "SUCCESS") {
                        if (RtbAmount != DtAmount) {
                            alert("You have changed the amount. Any contributions made so far will be updated with the new amount by the system when you save this record");
                        }
                        wsBackStage.validate_contribution_amount(Pln_prt_id, RtbAmount, FlxBenId, validate_contribution_amountSuccess, validate_contribution_amountFaliure)

                    }
                    else {
                        alert(result);
                        args.set_cancel(true);
                    }
                }
                function contribution_validate_dateEditFailure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                function validate_contribution_amountSuccess(result) {
                    if (result == "SUCCESS") {
                        FlxValFLag = "N";
                        rgFlex.get_masterTableView().fireCommand("Update", editedIndex);
                        FlxValFLag = "Y";
                    }
                    else {
                        alert(result);
                        args.set_cancel(true);
                    }
                }
                function validate_contribution_amountFaliure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                if (FlxValFLag == "N") {
                    if ($find("<%= ralpFlex.ClientID %>") != null) {
                        $find("<%= ralpFlex.ClientID %>").show("<%= rgFlex.ClientID %>");
                    }
                }
            }
            else {
                if ($find("<%= ralpFlex.ClientID %>") != null) {
                    $find("<%= ralpFlex.ClientID %>").show("<%= rgFlex.ClientID %>");
                }

            }

        }
        function rcbFlexType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbParticipantFlxType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfFlexPlanPartId" runat="server" />
<asp:HiddenField ID="hfPlnID" runat="server" />
<asp:HiddenField ID="hfOldAmount" runat="server" />
<asp:HiddenField ID="hfPlanTermDate" runat="server" />
<asp:HiddenField ID="hfPlanEffDate" runat="server" />
<asp:HiddenField ID="hfPlnPartTermDate" runat="server" />
<asp:HiddenField ID="hfPlnPartEffDate" runat="server" />
<asp:HiddenField ID="hfoldFlxTermDate" runat="server" />
<asp:HiddenField ID="hfoldFlxEffDate" runat="server" />
<asp:HiddenField ID="hfFlxPlanNum" runat="server" />
<table id="tblFlex" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwFlex" runat="server" Title="Flex Details" Width="800px"
                Modal="true" Height="350px" Behaviors="Move,close,Resize" Opacity="100" VisibleStatusbar="false"
                KeepInScreenBounds="true" OnClientShow="rwFlex_OnClientShow">
                <ContentTemplate>
                    <asp:UpdatePanel ID="upFlex" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <table id="tblFlexCont" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadTabStrip ID="rtsFlex" runat="server" MultiPageID="rmFlexModule" AutoPostBack="false"
                                            OnClientTabSelected="rtsFlex_OnClientTabSelected" SelectedIndex="0">
                                            <Tabs>
                                                <telerik:RadTab Text="Contributions" PageViewID="rpvContributions" Selected="true">
                                                </telerik:RadTab>
                                                <telerik:RadTab Text="Contribution Accruals" PageViewID="rpvContributionAccruals">
                                                </telerik:RadTab>
                                            </Tabs>
                                        </telerik:RadTabStrip>
                                        <telerik:RadMultiPage ID="rmFlexModule" runat="server" SelectedIndex="0" Width="100%">
                                            <telerik:RadPageView ID="rpvContributions" runat="server" Width="100%">
                                                <table id="tblContribution" runat="server" width="100%">
                                                    <tr>
                                                        <td align="center">
                                                            <telerik:RadGrid ID="rgFlex" runat="server" DataSourceID="edsFlex" GroupPanelPosition="Top"
                                                                ResolvedRenderMode="Classic" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                                                AllowAutomaticUpdates="true" Width="760px">
                                                                <ValidationSettings ValidationGroup="vgflex" />
                                                                <ClientSettings>
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" FrozenColumnsCount="2" />
                                                                    <ClientEvents OnGridCreated="rgFlex_OnGridCreated" OnCommand="rgFlex_OnCommand" />
                                                                    <Selecting AllowRowSelect="true" />
                                                                </ClientSettings>
                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRT_CON_AMT_ID,AMOUNT,EFFECTIVE_DATE,TERMINATION_DATE"
                                                                    ClientDataKeyNames="AMOUNT,EFFECTIVE_DATE,TERMINATION_DATE,FLX_BEN_ID" DataSourceID="edsFlex"
                                                                    CommandItemDisplay="Top" EditMode="InPlace">
                                                                    <CommandItemSettings AddNewRecordText="Add Flex Contribution" RefreshText="" />
                                                                    <Columns>
                                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                            UniqueName="FlexEditColumn">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                        </telerik:GridEditCommandColumn>
                                                                        <telerik:GridTemplateColumn DataField="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" DataType="System.Int32"
                                                                            FilterControlAltText="Filter FLEX_BENEFIT_TYPES.FLX_BEN_TYPE column" HeaderText="Flex Type"
                                                                            SortExpression="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" UniqueName="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE">
                                                                            <EditItemTemplate>
                                                                                <asp:Label ID="lblEditFlexBenType" runat="server" Text='<%# Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </EditItemTemplate>
                                                                            <InsertItemTemplate>
                                                                                <telerik:RadComboBox ID="rcbFlexType" runat="server" DataSourceID="sdsContriButionFlxType"
                                                                                    ResolvedRenderMode="Classic" DataTextField="flx_ben_type" DataValueField="flx_ben_id"
                                                                                    TabIndex="101" HighlightTemplatedItems="true" Filter="StartsWith" EmptyMessage=""
                                                                                    SelectedValue='<%# Bind("FLX_BEN_ID") %>' Width="110px" DropDownWidth="300px"
                                                                                    MarkFirstMatch="true" AllowCustomText="true" OnClientKeyPressing="rcbFlexType_OnClientKeyPressing"
                                                                                    Height="150px">
                                                                                    <HeaderTemplate>
                                                                                        <table width="300px">
                                                                                            <tr>
                                                                                                <td align="left" width="100px">
                                                                                                    <asp:Label ID="lblFlxTypeHdr" runat="server" Text="Flex Type"></asp:Label>
                                                                                                </td>
                                                                                                <td align="left" width="200px">
                                                                                                    <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ItemTemplate>
                                                                                        <table width="300px">
                                                                                            <tr>
                                                                                                <td align="left" width="100px">
                                                                                                    <asp:Label ID="lblflxTyp" runat="server" Text='<%# Eval("flx_ben_type") %>' SkinID="NoBold"></asp:Label>
                                                                                                </td>
                                                                                                <td align="left" width="200px">
                                                                                                    <asp:Label ID="lblFlxDescription" runat="server" Text='<%# Eval("description") %>'
                                                                                                        SkinID="NoBold"></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </ItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                                <asp:Label ID="lblFlxtypImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvFlxTyp" runat="server" ControlToValidate="rcbFlexType"
                                                                                    InitialValue="" ErrorMessage="Please select Flex Type" Display="Dynamic" ForeColor="Red"
                                                                                    ValidationGroup="vgFlex"></asp:RequiredFieldValidator>
                                                                            </InsertItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblFlexBenType" runat="server" Text='<%# Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                                Width="140px" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="140px" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                                            HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadNumericTextBox ID="rtbAmount" runat="server" Text='<%# Bind("AMOUNT") %>'
                                                                                    TabIndex="102" Width="85%" MaxLength="12" Type="Number" NumberFormat-DecimalDigits="2"
                                                                                    NumberFormat-GroupSeparator="0" EnabledStyle-HorizontalAlign="Right">
                                                                                </telerik:RadNumericTextBox>
                                                                                <asp:Label ID="lblAmountImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rtbAmount"
                                                                                    Display="Dynamic" ErrorMessage="Please enter Amount" ForeColor="Red" ValidationGroup="vgflex"></asp:RequiredFieldValidator>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblAmount" runat="server" Text='<%# Eval("AMOUNT","{0:n2}") %>' SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="140px" />
                                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="140px" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                                                            UniqueName="EFFECTIVE_DATE">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadDatePicker ID="rdpFlexEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                                                    MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px">
                                                                                    <DateInput ID="diFlexEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                        TabIndex="103">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                                <asp:Label ID="lblFlexEffDateImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvFlexEffDate" runat="server" ControlToValidate="rdpFlexEffDate"
                                                                                    ErrorMessage="Please enter Effective Date" Display="Dynamic" ForeColor="Red"
                                                                                    ValidationGroup="vgFlex"></asp:RequiredFieldValidator>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblFlexEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                                Width="120px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadDatePicker ID="rdpFlexTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                                                                    MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px">
                                                                                    <DateInput ID="diFlexTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                        TabIndex="104">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblFlexTerm" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="REMARKS" FilterControlAltText="Filter REMARKS column"
                                                                            HeaderText="Remark" SortExpression="REMARKS" UniqueName="REMARKS">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadTextBox ID="rtbRemarks" runat="server" Text='<%# Bind("REMARKS") %>'
                                                                                    TabIndex="105" Width="95%" MaxLength="30">
                                                                                </telerik:RadTextBox>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblRemarks" runat="server" Text='<%# Eval("REMARKS") %>' SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="240px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="240px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                            ConfirmTextFields="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" ConfirmTextFormatString="Are you sure want to delete the Flex Contribution - {0}?"
                                                                            UniqueName="DeleteCommandcolumn">
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                            <asp:EntityDataSource ID="edsFlex" runat="server" ConnectionString="name=EnrollFlexEntities"
                                                                DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                                                                EnableInsert="True" EnableUpdate="True" EntitySetName="PART_CONTRIBUTION_AMOUNTS"
                                                                Include="FLEX_BENEFIT_TYPES" Where="it.PLN_PRT_ID=@PLN_PRT_ID" OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC">
                                                                <WhereParameters>
                                                                    <asp:ControlParameter ControlID="hfFlexPlanPartId" Name="PLN_PRT_ID" DbType="Int32"
                                                                        PropertyName="Value" />
                                                                </WhereParameters>
                                                                <InsertParameters>
                                                                    <asp:ControlParameter ControlID="hfFlexPlanPartId" Name="PLN_PRT_ID" DbType="Int32"
                                                                        PropertyName="Value" />
                                                                </InsertParameters>
                                                            </asp:EntityDataSource>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </telerik:RadPageView>
                                            <telerik:RadPageView ID="rpvContributionAccruals" runat="server" Width="100%">
                                                <table id="tblParticipant" runat="server" width="100%">
                                                    <tr>
                                                        <td align="center">
                                                            <telerik:RadGrid ID="rgparticipant" runat="server" DataSourceID="edsparticipant"
                                                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                                                                AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" Width="760px">
                                                                <ValidationSettings ValidationGroup="vgParticipant" />
                                                                <ClientSettings>
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                                    <ClientEvents OnCommand="rgparticipant_OnCommand" OnGridCreated="rgparticipant_OnGridCreated" />
                                                                    <Selecting AllowRowSelect="true" />
                                                                </ClientSettings>
                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRT_CON_ID" DataSourceID="edsparticipant"
                                                                    CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                                    <CommandItemSettings AddNewRecordText="Add Participant Contributions" RefreshText="" />
                                                                    <Columns>
                                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                            UniqueName="ParticipantEditColumn">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                                        </telerik:GridEditCommandColumn>
                                                                        <telerik:GridTemplateColumn DataField="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" DataType="System.Int32"
                                                                            FilterControlAltText="Filter FLEX_BENEFIT_TYPES.FLX_BEN_TYPE column" HeaderText="Flex Benefit"
                                                                            SortExpression="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" UniqueName="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE">
                                                                            <InsertItemTemplate>
                                                                                <telerik:RadComboBox ID="rcbParticipantFlxType" runat="server" DataSourceID="sdsContriButionFlxType"
                                                                                    SelectedValue='<%# Bind("FLX_BEN_ID") %>' DataValueField="flx_ben_id" DataTextField="flx_ben_type"
                                                                                    AppendDataBoundItems="true" MarkFirstMatch="true" EmptyMessage="Select" DropDownWidth="280px"
                                                                                    Filter="StartsWith" HighlightTemplatedItems="true" Height="150px" Width="110px"
                                                                                    TabIndex="201" OnClientKeyPressing="rcbParticipantFlxType_OnClientKeyPressing">
                                                                                    <HeaderTemplate>
                                                                                        <table width="280px">
                                                                                            <tr>
                                                                                                <td align="left" width="100px">
                                                                                                    <asp:Label ID="lblFlxBenTypeHdr" runat="server" Text="Flex Type"></asp:Label>
                                                                                                </td>
                                                                                                <td align="left" width="180px">
                                                                                                    <asp:Label ID="lblBenDescHdr" runat="server" Text="Description"></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ItemTemplate>
                                                                                        <table width="280px">
                                                                                            <tr>
                                                                                                <td align="left" width="100px">
                                                                                                    <asp:Label ID="lblflxBenTyp" runat="server" Text='<%# Eval("flx_ben_type") %>' SkinID="NoBold"></asp:Label>
                                                                                                </td>
                                                                                                <td align="left" width="180px">
                                                                                                    <asp:Label ID="lblFlxBenDescription" runat="server" Text='<%# Eval("description") %>'
                                                                                                        SkinID="NoBold"></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </ItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                                <asp:Label ID="lblPartiFlxtypImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvParticipantFlxTyp" runat="server" ControlToValidate="rcbParticipantFlxType"
                                                                                    ErrorMessage="Please Select Flex Type" Display="Dynamic" ForeColor="Red" ValidationGroup="vgParticipant"></asp:RequiredFieldValidator>
                                                                            </InsertItemTemplate>
                                                                            <EditItemTemplate>
                                                                                <asp:Label ID="lblEditFlxBenType" runat="server" Text='<%# Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblParticipantFlxBenType" runat="server" Text='<%# Eval("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn HeaderText="Sequence" UniqueName="RowCount">
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblRowCount" runat="server" SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="CONTRIBUTION_DATE" DataType="System.DateTime"
                                                                            FilterControlAltText="Filter CONTRIBUTION_DATE column" HeaderText="Contribution Date"
                                                                            SortExpression="CONTRIBUTION_DATE" UniqueName="CONTRIBUTION_DATE">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadDatePicker ID="rdpContributionDate" runat="server" DbSelectedDate='<%# Bind("CONTRIBUTION_DATE") %>'
                                                                                    MaxDate="01-01-3000" MinDate="01-01-1800" Width="120px">
                                                                                    <DateInput ID="DiContribution" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                                                        TabIndex="202">
                                                                                    </DateInput>
                                                                                </telerik:RadDatePicker>
                                                                                <asp:Label ID="lblConEffImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvConEffDate" runat="server" ControlToValidate="rdpContributionDate"
                                                                                    ErrorMessage="Please enter Contribution Date" Display="Dynamic" ForeColor="Red"
                                                                                    ValidationGroup="vgParticipant"></asp:RequiredFieldValidator>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblContriDate" runat="server" Text='<%# Eval("CONTRIBUTION_DATE","{0:MM-dd-yyyy}") %>'
                                                                                    SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="170px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                                            HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadNumericTextBox ID="rntbAmount" runat="server" Text='<%# Bind("AMOUNT") %>'
                                                                                    TabIndex="203" MaxLength="12" Width="90%" NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator=""
                                                                                    EnabledStyle-HorizontalAlign="Right">
                                                                                </telerik:RadNumericTextBox>
                                                                                <asp:Label ID="lblAmountImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                                                    ErrorMessage="Please enter Amount" Display="Dynamic" ForeColor="Red" ValidationGroup="vgParticipant"></asp:RequiredFieldValidator>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblAmount" runat="server" Text='<%# Eval("AMOUNT","{0:n2}") %>' SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                                            HeaderText="Comment" SortExpression="MEMO" UniqueName="MEMO">
                                                                            <EditItemTemplate>
                                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' MaxLength="80"
                                                                                    TabIndex="204" Width="95%">
                                                                                </telerik:RadTextBox>
                                                                            </EditItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="AUTO_GENERATED_FLAG" FilterControlAltText="Filter AUTO_GENERATED_FLAG column"
                                                                            HeaderText="Auto?" SortExpression="AUTO_GENERATED_FLAG" UniqueName="AUTO_GENERATED_FLAG">
                                                                            <EditItemTemplate>
                                                                                <asp:CheckBox ID="cbAuto" runat="server" Checked='<%# IIF(Eval("AUTO_GENERATED_FLAG")="Y","True","False") %>'
                                                                                    TabIndex="205" Enabled="false" />
                                                                            </EditItemTemplate>
                                                                            <InsertItemTemplate>
                                                                                <asp:CheckBox ID="cbAuto" runat="server" Enabled="false" TabIndex="205" />
                                                                            </InsertItemTemplate>
                                                                            <ItemTemplate>
                                                                                <asp:CheckBox ID="cbAuto" runat="server" Checked='<%# IIF(Eval("AUTO_GENERATED_FLAG")="Y","True","False") %>'
                                                                                    Enabled="false" />
                                                                            </ItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                            ConfirmTextFields="FLEX_BENEFIT_TYPES.FLX_BEN_TYPE" ConfirmTextFormatString="Are you sure want to delete the Flex Contribution - {0}?"
                                                                            UniqueName="DeleteCommandcolumn">
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                                                                Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                    <EditFormSettings>
                                                                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                                                        </EditColumn>
                                                                    </EditFormSettings>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </telerik:RadPageView>
                                        </telerik:RadMultiPage>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:EntityDataSource ID="edsparticipant" runat="server" ConnectionString="name=EnrollFlexEntities"
                DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PARTICIPANT_CONTRIBUTIONS"
                Include="FLEX_BENEFIT_TYPES" Where="it.PLN_PRT_ID=@PLN_PRT_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfFlexPlanPartId" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:Parameter Name="AUTO_GENERATED_FLAG" DbType="String" />
                    <asp:ControlParameter ControlID="hfFlexPlanPartId" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="AUTO_GENERATED_FLAG" DbType="String" />
                    <asp:ControlParameter ControlID="hfFlexPlanPartId" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsContriButionFlxType" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	fbt.flx_ben_id
	, fbt.flx_ben_type
	, fbt.description
FROM
	flex_benefit_types  fbt
WHERE
	EXISTS
		(
		  SELECT
			  1
		  FROM
			 plan_flex_benefits pfb
		  WHERE
			pfb.pln_id = :P_PLN_ID
		  AND
			pfb.flx_ben_id = fbt.flx_ben_id
		)">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPlnID" Name="P_PLN_ID" DbType="Int32" PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpFlex" runat="server">
</telerik:RadAjaxLoadingPanel>
