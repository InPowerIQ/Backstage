<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimPosting.ascx.vb"
    Inherits="Tools_ucClaimPosting" %>
<asp:HiddenField ID="hfPostingRecID" runat="server" />
<asp:HiddenField ID="hfPostingGrpID" runat="server" />
<asp:HiddenField ID="hfAmount" runat="server" />
<asp:HiddenField ID="hfPageName" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpClaimPosting" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadAjaxManagerProxy ID="ramSearchReceipt" runat="server">
    <%--  <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="tblClaimPost">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblClaimPost" LoadingPanelID="ralpClaimPosting" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>--%>
</telerik:RadAjaxManagerProxy>
<table id="tblClaimPost" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <table runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgReceiptApplication" runat="server" DataSourceID="edsReceiptApplications"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="true"
                            Width="100%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" MasterTableView-AllowAutomaticInserts="True">
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnBatchEditOpened="rgReceiptApplication_OnBatchEditOpened" OnBatchEditOpening="rgReceiptApplication_OnBatchEditOpening"
                                    OnGridCreated="rgReceiptApplication_OnGridCreated" OnBatchEditCellValueChanged="rgReceiptApplication_OnBatchEditCellValueChanged" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_REC_ID,GRP_ID,PM_REC_APPLIED_AMOUNT"
                                ClientDataKeyNames="GRP_ID, PM_REC_APP_ID,PM_REC_APPLIED_AMOUNT" EditMode="Batch"
                                DataSourceID="edsReceiptApplications" CommandItemDisplay="top">
                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                <CommandItemSettings AddNewRecordText="Add Receipt Application" ShowCancelChangesButton="true"
                                    ShowSaveChangesButton="true" RefreshText="" />
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="PM_REC_APPLIED_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter PM_REC_APPLIED_AMOUNT column" HeaderText="Amount"
                                        SortExpression="PM_REC_APPLIED_AMOUNT" UniqueName="PM_REC_APPLIED_AMOUNT">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rtbAppliedAmount" NumberFormat-DecimalDigits="2" runat="server"
                                                TabIndex="1" EnabledStyle-HorizontalAlign="Right" Width="85%" Text='<%# Bind("PM_REC_APPLIED_AMOUNT") %>'>
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblEAppliedAmount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAppliedAmount" runat="server" Display="Dynamic"
                                                ErrorMessage="Please enter Amount" ForeColor="Red" ControlToValidate="rtbAppliedAmount"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAppliedAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PM_REC_APPLIED_AMOUNT")) %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="10%" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="10%" HorizontalAlign="Right" VerticalAlign="top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="AMD_BATCH_NUMBER" FilterControlAltText="Filter AMD_BATCH_NUMBER column"
                                        HeaderText="AMD Batch" SortExpression="AMD_BATCH_NUMBER" UniqueName="AMD_BATCH_NUMBER">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbAmdBatch" Width="85%" runat="server" Text='<%# Bind("AMD_BATCH_NUMBER") %>'
                                                TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblEAmdBatch" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAmdBatch" runat="server" Display="Dynamic" ErrorMessage="Please enter AMD Batch"
                                                ForeColor="Red" ControlToValidate="rtbAmdBatch"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAmdBatch" runat="server" SkinID="NoBold" Text='<%# Eval("AMD_BATCH_NUMBER") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="10%" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="10%" HorizontalAlign="Center" VerticalAlign="top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="AMD_BATCH_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter AMD_BATCH_DATE column" HeaderText="AMD Date" SortExpression="AMD_BATCH_DATE"
                                        UniqueName="AMD_BATCH_DATE">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpAmdBatchDate" runat="server" Width="85%" TabIndex="3"
                                                DbSelectedDate='<%# Bind("AMD_BATCH_DATE") %>'>
                                                <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblEAmdDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAmdDate" runat="server" Display="Dynamic" ErrorMessage="Please enter AMD Date"
                                                ForeColor="Red" ControlToValidate="rdpAmdBatchDate"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAmdBatchDate" runat="server" SkinID="NoBold" Text='<%# Eval("AMD_BATCH_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="10%" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="10%" HorizontalAlign="Center" VerticalAlign="top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="APPLIED_TO" FilterControlAltText="Filter APPLIED_TO column"
                                        HeaderText="Applied To" SortExpression="APPLIED_TO" UniqueName="APPLIED_TO">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbEPAppliedTo" runat="server" Width="90%" TabIndex="4"
                                                SelectedValue='<%# Bind("APPLIED_TO") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ATHLETIC" Value="ATHLETIC" />
                                                    <telerik:RadComboBoxItem runat="server" Text="COUNSELING" Value="COUNSELING" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAppliedTo" runat="server" SkinID="NoBold" Text='<%# Eval("APPLIED_TO") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Width="10%" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="10%" HorizontalAlign="Left" VerticalAlign="top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ReclaimAmt" HeaderText="Reclaim Amount" Visible="false">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbReclaimAmt" NumberFormat-DecimalDigits="2" runat="server"
                                                ClientEvents-OnBlur="rntbReclaimAmt_OnBlur" TabIndex="1" EnabledStyle-HorizontalAlign="Right"
                                                Width="90%" MaxLength="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                        <ItemStyle VerticalAlign="Top" Width="10%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="AfterReclaim" HeaderText="After Reclaim"
                                        Visible="false">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbAfterReclaimAmt" NumberFormat-DecimalDigits="2"
                                                runat="server" EnabledStyle-HorizontalAlign="Right" Width="90%" MaxLength="12"
                                                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                        <ItemStyle VerticalAlign="Top" Width="10%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn"
                                        ConfirmTextFormatString="Are you sure you want to delete this Receipts - {0}?"
                                        ConfirmTextFields="PM_REC_APPLIED_AMOUNT">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsReceiptApplications" runat="server" ConnectionString="name=EntitiesPMReceipt"
                            DefaultContainerName="EntitiesPMReceipt" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="PM_RECEIPT_APPLICATIONS"
                            Where="it.PM_REC_ID=@PM_REC_ID">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPostingRecID" Name="PM_REC_ID" PropertyName="Value"
                                    DbType="Int32" />
                            </WhereParameters>
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPostingRecID" Name="PM_REC_ID" PropertyName="Value"
                                    DbType="Int32" />
                                <asp:ControlParameter ControlID="hfPostingGrpID" Name="GRP_ID" PropertyName="Value"
                                    DbType="Int32" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPostingRecID" Name="PM_REC_ID" PropertyName="Value"
                                    DbType="Int32" />
                                <asp:ControlParameter ControlID="hfPostingGrpID" Name="GRP_ID" PropertyName="Value"
                                    DbType="Int32" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <br />
                <tr>
                    <td align="right">
                        <telerik:RadButton ID="rbAmdPostReceipt" runat="server" Text="Post" OnClientClicking="rbAmdPostReceipt_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Button ID="btnPosting" runat="server" Style="display: none;" />
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbAppliedTotal" NumberFormat-DecimalDigits="2" runat="server"
                            ReadOnly="true" EnabledStyle-HorizontalAlign="Right" Width="160px" Visible="false"
                            onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadNumericTextBox>
                    </td>
                    <td width="465px">
                    </td>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbReclaimTotal" NumberFormat-DecimalDigits="2" ReadOnly="true"
                            runat="server" EnabledStyle-HorizontalAlign="Right" Width="150px" Visible="false"
                            onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadNumericTextBox>
                    </td>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbAfterReclaimTotal" NumberFormat-DecimalDigits="2"
                            ReadOnly="true" runat="server" EnabledStyle-HorizontalAlign="Right" Width="150px"
                            Visible="false" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadNumericTextBox>
                    </td>
                </tr>
            </table>
            <table>
                <tr align="center">
                    <td width="350px">
                    </td>
                    <td>
                        <telerik:RadButton ID="rbReClaim" runat="server" Text="Reclaim" OnClientClicking="rbReClaim_OnClientClicking"
                            ToolTip="Reclaim" Visible="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" ToolTip="Cancel" Visible="false">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<div id="divClaimPost" runat="server">
    <telerik:RadScriptBlock ID="rsbClaimPost" runat="server">
        <script type="text/javascript">
            var claimPostWindowID, itemIndex;
            var ReclaimTot = 0, AfterReclaimTot = 0;
            function ucClaimPost(recID, amount, windowID, grpID) {
                document.getElementById("<%= hfPostingRecID.ClientID %>").value = recID;
                document.getElementById("<%= hfAmount.ClientID %>").value = amount;
                claimPostWindowID = windowID;
                document.getElementById("<%= hfPostingGrpID.ClientID %>").value = grpID;
                $find(claimPostWindowID).show();
                document.getElementById("<%= btnPosting.ClientID %>").click();
                return false;
            }

            function rgReceiptApplication_OnBatchEditOpening(sender, args) {
                if (document.getElementById("<%= hfPageName.ClientID%>").value == "ReClaim") {
                    if (args.get_columnUniqueName() == "PM_REC_APPLIED_AMOUNT" || args.get_columnUniqueName() == "AMD_BATCH_NUMBER" || args.get_columnUniqueName() == "AMD_BATCH_DATE" || args.get_columnUniqueName() == "APPLIED_TO") {
                        args.set_cancel(true);
                    }
                }
            }

            function rgReceiptApplication_OnBatchEditOpened(sender, args) {

                var amount = $telerik.findControl(args.get_cell(), "rtbAppliedAmount");
                if (args.get_columnUniqueName() == "PM_REC_APPLIED_AMOUNT") {
                    if (amount.get_value() == "")
                        amount.set_value(".00");
                }
                if (args.get_columnUniqueName() == "APPLIED_TO") {
                    var appliedTo = $telerik.findControl(args.get_cell(), "rcbEPAppliedTo").findItemByText("HEALTH");
                    appliedTo.select();
                }
                if (args.get_columnUniqueName() == "GRP_ID") {

                    var grpID = $telerik.findElement(args.get_cell(), "lblEGrpID")
                    grpID.innerHTML = document.getElementById("<%=hfPostingGrpID.ClientID %>").value;
                }
            }

            function rgReceiptApplication_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_columnUniqueName() == "AfterReclaim") {
                    if (sender.get_batchEditingManager().getCellValue(args.get_cell()) == "")
                        args.get_cell().style.backgroundColor = "";
                    else
                        args.get_cell().style.backgroundColor = "#FF6A6A";
                }
            }

            function rgReceiptApplication_OnGridCreated(sender, args) {

                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 10 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            function rbAmdPostReceipt_OnClientClicking(sender, args) {
                if ($find("<%= rgReceiptApplication.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReceiptApplication.ClientID %>").get_masterTableView())) {
                    alert("Please Save or Cancel the changes.");
                    args.set_cancel(true);
                }
                else {
                    wsPMSystem.PostReceipt(document.getElementById("<%= hfPostingRecID.ClientID %>").value, document.getElementById("<%= hfAmount.ClientID %>").value,
                                 function PostReceiptSuccess(result) {

                                     if (result.split("|")[0] == "SUCCESS") {
                                         alert("Posted Successfully");
                                         ucPostReceiptAction("Y", result.split("|")[0]);
                                     }
                                     else
                                         alert(result.split("|")[0]);
                                     ucPostReceiptAction("Y", result.split("|")[0]);
                                 },
                                  function PostReceiptFailure() {
                                      alert("Problem while posting a receipt. Please contact administrator");
                                  });
                    return false;
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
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

            function rbReClaim_OnClientClicking(sender, args) {
                var grid = $find("<%= rgReceiptApplication.ClientID%>");

                if ($find("<%= rntbReclaimTotal.ClientID%>") != null) {
                    if ($find("<%= rntbReclaimTotal.ClientID%>").get_value() == "") {
                        alert("Please enter the Reclaim Amount");
                        args.set_cancel(true);
                    }
                    else {
                        var res = confirm("Are you sure you want to Reclaim?");
                        if (res == false) {
                            args.set_cancel(true);
                        }
                        else {
                            var ReclaimXML = "<reclaims>"
                            for (var itemIndex = 0; itemIndex < grid.get_masterTableView().get_dataItems().length; itemIndex++) {
                                var row = grid.get_masterTableView().get_dataItems()[itemIndex];
                                var ReclaimAmt_Cell = row.get_cell("ReclaimAmt");
                                var ReclaimAmt_CellValue = grid.get_batchEditingManager().getCellValue(ReclaimAmt_Cell);
                                if (ReclaimAmt_CellValue == "") {
                                    ReclaimAmt_CellValue = "0";
                                }

                                ReclaimXML = ReclaimXML + "<reclaim>"
                                ReclaimXML = ReclaimXML + "<pm_rec_app_id>" + grid.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("PM_REC_APP_ID") + "</pm_rec_app_id>"
                                ReclaimXML = ReclaimXML + "<reclaim_amount>" + ReclaimAmt_CellValue.replace(/,/, "") + "</reclaim_amount>"
                                ReclaimXML = ReclaimXML + "</reclaim>"
                            }
                            ReclaimXML = ReclaimXML + "</reclaims>"
                            wsPMSystem.Reclaim(document.getElementById("<%= hfPostingRecID.ClientID %>").value, ReclaimXML, ReclaimSuccess, ReclaimFailure);
                        }
                    }
                }
                else {
                    if ($telerik.findControl(grid.get_masterTableView().get_dataItems()[0].get_element(), "rntbReclaimAmt") == null) {
                        alert("Please enter the Reclaim Amount");
                        args.set_cancel(true);
                    }

                    else {
                        var res = confirm("Are you sure you want to Reclaim?");
                        if (res == false) {
                            args.set_cancel(true);
                        }
                        else {
                            var ReclaimXML = "<reclaims>"
                            for (var itemIndex = 0; itemIndex < grid.get_masterTableView().get_dataItems().length; itemIndex++) {
                                var row = grid.get_masterTableView().get_dataItems()[itemIndex];
                                var ReclaimAmt_Cell = row.get_cell("ReclaimAmt");
                                var ReclaimAmt_CellValue = grid.get_batchEditingManager().getCellValue(ReclaimAmt_Cell);
                                if (ReclaimAmt_CellValue == "") {
                                    ReclaimAmt_CellValue = "0";
                                }

                                ReclaimXML = ReclaimXML + "<reclaim>"
                                ReclaimXML = ReclaimXML + "<pm_rec_app_id>" + grid.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("PM_REC_APP_ID") + "</pm_rec_app_id>"
                                ReclaimXML = ReclaimXML + "<reclaim_amount>" + ReclaimAmt_CellValue.replace(/,/, "") + "</reclaim_amount>"
                                ReclaimXML = ReclaimXML + "</reclaim>"
                            }
                            ReclaimXML = ReclaimXML + "</reclaims>"
                            $find("<%=ralpClaimPosting.ClientID %>").show("<%=tblClaimPost.ClientID %>");
                            wsPMSystem.Reclaim(document.getElementById("<%= hfPostingRecID.ClientID%>").value, ReclaimXML, ReclaimSuccess, ReclaimFailure);
                        }
                    }
                }
            }

            // Updated By Vignesh Babu.S.S on 12-23-2016 To Hide Ajax Loading Panel when retVal is not SUCCESS
            function ReclaimSuccess(retVal) {
                if (retVal != "SUCCESS") {
                    $find("<%=ralpClaimPosting.ClientID %>").hide("<%=tblClaimPost.ClientID %>");
                    alert(retVal);
                }
                else {
                    $find("<%= rgReceiptApplication.ClientID%>").get_masterTableView().rebind();
                    $find("<%=ralpClaimPosting.ClientID %>").hide("<%=tblClaimPost.ClientID %>");
                }
            }

            function ReclaimFailure(retVal) {
                $find("<%=ralpClaimPosting.ClientID %>").hide("<%=tblClaimPost.ClientID %>");
                alert(retVal.get_message());
            }

            function rntbReclaimAmt_OnBlur(sender, args) {
                var lblAppliedAmount, AfterReclaim = 0;
                ReclaimTot = 0;
                AfterReclaimTot = 0;
                var grid = $find("<%= rgReceiptApplication.ClientID%>");
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("ReclaimAmt_rntbReclaimAmt", "AfterReclaim_rntbAfterReclaimAmt")).set_value("");

                    for (var itemIndex = 0; itemIndex < grid.get_masterTableView().get_dataItems().length; itemIndex++) {
                        lblAppliedAmount = $telerik.findElement(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "lblAppliedAmount").innerHTML.replace(/,/, "");
                        var row = grid.get_masterTableView().get_dataItems()[itemIndex];
                        var ReclaimAmt_Cell = row.get_cell("ReclaimAmt");
                        var ReclaimAmt_CellValue = grid.get_batchEditingManager().getCellValue(ReclaimAmt_Cell);
                        var AfterReclaim_Cell = row.get_cell("AfterReclaim");
                        var AfterReclaim_CellValue = grid.get_batchEditingManager().getCellValue(AfterReclaim_Cell);

                        if ($telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbReclaimAmt") != undefined) {
                            ReclaimTot = parseFloat(ReclaimTot) + $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbReclaimAmt").get_value();
                        }
                        else {
                            var ReclaimValue = 0;

                            if (ReclaimAmt_CellValue != "")
                                ReclaimValue = ReclaimAmt_CellValue.replace(/,/, "");

                            ReclaimTot = parseFloat(ReclaimTot) + parseFloat(ReclaimValue);
                        }

                        if ($telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbAfterReclaimAmt") != undefined) {
                            AfterReclaimTot = parseFloat(AfterReclaimTot) + $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbAfterReclaimAmt").get_value();
                        }
                        else {
                            var AfterReclaimValue = 0;

                            if (AfterReclaim_CellValue != "")
                                AfterReclaimValue = AfterReclaim_CellValue.replace(/,/, "");

                            AfterReclaimTot = parseFloat(AfterReclaimTot) + parseFloat(AfterReclaimValue);
                        }

                        if ($find("<%= rntbReclaimTotal.ClientID%>") != null) {
                            $find("<%= rntbReclaimTotal.ClientID%>").set_value(ReclaimTot);
                            $find("<%= rntbAfterReclaimTotal.ClientID%>").set_value(AfterReclaimTot);
                        }
                    }

                }
                else {
                    for (var itemIndex = 0; itemIndex < grid.get_masterTableView().get_dataItems().length; itemIndex++) {
                        lblAppliedAmount = $telerik.findElement(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "lblAppliedAmount").innerHTML.replace(/,/, "");
                        var row = grid.get_masterTableView().get_dataItems()[itemIndex];
                        var ReclaimAmt_Cell = row.get_cell("ReclaimAmt");
                        var ReclaimAmt_CellValue = grid.get_batchEditingManager().getCellValue(ReclaimAmt_Cell);
                        var AfterReclaim_Cell = row.get_cell("AfterReclaim");
                        var AfterReclaim_CellValue = grid.get_batchEditingManager().getCellValue(AfterReclaim_Cell);

                        if ($telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbReclaimAmt") != undefined) {
                            AfterReclaim = lblAppliedAmount - $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbReclaimAmt").get_value();
                            ReclaimTot = parseFloat(ReclaimTot) + $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbReclaimAmt").get_value();
                        }
                        else {
                            var ReclaimValue = 0;

                            if (ReclaimAmt_CellValue != "")
                                ReclaimValue = ReclaimAmt_CellValue.replace(/,/, "");

                            ReclaimTot = parseFloat(ReclaimTot) + parseFloat(ReclaimValue);
                        }

                        if ($telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbAfterReclaimAmt") != undefined) {
                            $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbAfterReclaimAmt").set_value(AfterReclaim);
                            AfterReclaimTot = parseFloat(AfterReclaimTot) + $telerik.findControl(grid.get_masterTableView().get_dataItems()[itemIndex].get_element(), "rntbAfterReclaimAmt").get_value();
                        }
                        else {
                            var AfterReclaimValue = 0;

                            if (AfterReclaim_CellValue != "")
                                AfterReclaimValue = AfterReclaim_CellValue.replace(/,/, "");

                            AfterReclaimTot = parseFloat(AfterReclaimTot) + parseFloat(AfterReclaimValue);
                        }

                        if ($find("<%= rntbReclaimTotal.ClientID%>") != null) {
                            $find("<%= rntbReclaimTotal.ClientID%>").set_value(ReclaimTot);
                            $find("<%= rntbAfterReclaimTotal.ClientID%>").set_value(AfterReclaimTot);
                        }
                    }
                }

            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
</div>
