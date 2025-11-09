<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucExportBatch.ascx.vb"
    Inherits="Tools_Payroll_ucExportBatch" %>
<telerik:RadAjaxLoadingPanel ID="ralpExportBatches" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbReconciliationTaxSummaryRTS" runat="server">
    <script type="text/javascript">

        function ucExportBatchReturn(MT_EXP_BCH_ID) {
            document.getElementById("<%= hfMtExpBchID.ClientID %>").value = MT_EXP_BCH_ID;
            document.getElementById("<%= btnSelExportBatch.ClientID %>").click();
        }

        function rbETDel_OnClientClicking(sender, args) {
            if (confirm("Are you sure you want to delete this Batch?") == true) {
                document.getElementById("<%= hfMtExpBchID.ClientID %>").value = "";
            }
            else {
                args.set_cancel(true);
            }
        }

        function imgAddBatch_OnClientClick(sender) {
            document.getElementById("<%= hfMtExpBchID.ClientID %>").value = "";
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
 
    </script>
</telerik:RadScriptBlock>
<table id="tblExportBatches" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td style="width: 100%">
            <table runat="server">
                <tr>
                    <td>
                        <telerik:RadDataForm ID="rdfReconciliationTaxSummaryRTS" Width="100%" runat="server"
                            DataSourceID="edsReconciliationTaxSummary" resolvedrendermode="Classic" DataKeyNames="MT_EXP_BCH_ID">
                            <ValidationSettings ValidationGroup="valRecTaxSummary" />
                            <InsertItemTemplate>
                                <table runat="server" width="100%">
                                    <tr>
                                        <td valign="top" width="1%">
                                        </td>
                                        <td valign="top" width="80px">
                                            <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                                        </td>
                                        <td valign="top" width="260px">
                                            <telerik:RadTextBox ID="rtbBatchName" runat="server" MaxLength="60" TabIndex="1"
                                                Width="230px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Text='<%# Bind("BATCH_NAME") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblMandBatchName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvBatchName" runat="server" ControlToValidate="rtbBatchName"
                                                Display="Dynamic" ErrorMessage="Please enter Batch Name" ForeColor="Red" ValidationGroup="valRecTaxSummary"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" width="70px">
                                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                        </td>
                                        <td valign="top" width="130px">
                                            <telerik:RadDatePicker ID="rdpBatchDate" Width="100px" runat="server" DbSelectedDate='<%# Bind("BATCH_DATE") %>'
                                                Enabled="false">
                                                <DateInput ID="diBatchdate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>                                            
                                            </label>
                                        </td>
                                        <td valign="top" width="60px">
                                            <asp:Label ID="lblFilename" runat="server" Text="Filename"></asp:Label>
                                        </td>
                                        <td valign="top" width="245px">
                                            <telerik:RadTextBox ID="rtbFileNameWoExt" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="230px" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" TabIndex="2"
                                                Text='<%# Bind("FILENAME_WO_EXT") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblMandFilename" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvFileNameWoExt" runat="server" ControlToValidate="rtbFileNameWoExt"
                                                Display="Dynamic" ErrorMessage="Please enter Filename" ForeColor="Red" ValidationGroup="valRecTaxSummary"></asp:RequiredFieldValidator>
                                        </td>                                        
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td align="center" style="padding-left: 130px" width="600px">
                                            <telerik:RadButton ID="rbInsert" runat="server" Text="Save" CommandName="PerformInsert"
                                                TabIndex="3" ValidationGroup="valRecTaxSummary" ToolTip="Save">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                TabIndex="4" ToolTip="Cancel">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <table runat="server" width="100%">
                                    <tr>
                                        <td valign="top" width="3%">
                                            <asp:ImageButton ID="imgAddBatch" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Insert" OnClientClick="return imgAddBatch_OnClientClick(this)"
                                                Width="18px" Height="18px" />
                                        </td>
                                        <td valign="top" width="80px">
                                            <asp:Label ID="lbleBatchName" runat="server" Text="Batch Name"></asp:Label>
                                        </td>
                                        <td valign="top" width="260px">
                                            <telerik:RadTextBox ID="rtbBatchName" runat="server" Width="230px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" TabIndex="1" Text='<%# Bind("BATCH_NAME") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lbleMandBatchName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfveBatchName" runat="server" ControlToValidate="rtbBatchName"
                                                Display="Dynamic" ErrorMessage="<br/>Please enter Batch Name" ForeColor="Red"
                                                ValidationGroup="valRecTaxSummary"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" width="70px">
                                            <asp:Label ID="lbleBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                        </td>
                                        <td valign="top" width="130px">
                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("BATCH_DATE") %>'
                                                Enabled="false">
                                                <DateInput ID="diBatchdate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" ReadOnly="true">
                                                </DateInput>
                                            </telerik:RadDatePicker>                                           
                                        </td>
                                        <td valign="top" width="60px">
                                            <asp:Label ID="lbleFilename" runat="server" Text="Filename"></asp:Label>
                                        </td>
                                        <td valign="top" width="240px">
                                            <telerik:RadTextBox ID="rtbFileNameWoExt" runat="server" Width="225px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" TabIndex="2" Text='<%# Bind("FILENAME_WO_EXT") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lbleMandFilename" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfveFileNameWoExt" runat="server" ControlToValidate="rtbFileNameWoExt"
                                                Display="Dynamic" ErrorMessage="<br/>Please enter Filename" ForeColor="Red" ValidationGroup="valRecTaxSummary"></asp:RequiredFieldValidator>
                                        </td>
                                        <td width="1%">
                                            <telerik:RadTextBox ID="rtbeFilename" runat="server" Visible="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td align="center" style="padding-left: 100px" width="600px">
                                            <telerik:RadButton ID="rbETUpdate" runat="server" Text="Update" CommandName="Update"
                                                TabIndex="3" ValidationGroup="valRecTaxSummary" ToolTip="Update">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbETCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                TabIndex="4" ToolTip="Cancel">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbETDel" runat="server" Text="Delete" CommandName="Delete"
                                                ToolTip="Delete" TabIndex="5" ValidationGroup="valRecTaxSummary" OnClientClicking="rbETDel_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </EditItemTemplate>
                            <ItemTemplate>
                            </ItemTemplate>
                            <EmptyDataTemplate>
                                <table width="100%" runat="server">
                                    <tr>
                                        <td valign="top" width="1%">
                                        </td>
                                        <td valign="top" width="80px">
                                            <asp:Label ID="lbledBatchName" runat="server" Text="Batch Name">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" width="260px">
                                            <telerik:RadTextBox ID="rtbBatchName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="250px" onkeydown="PreventBackSpaceTemp(this, event);" runat="server" TabIndex="1">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="70px">
                                            <asp:Label ID="lbledBatchDate" runat="server" Text="Batch Date">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" width="130px">
                                            <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px" Enabled="false">
                                                <DateInput ID="diBatchdate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" ReadOnly="true">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" width="60px">
                                            <asp:Label ID="lbledFileName" runat="server" Text="Filename">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" width="250px">
                                            <telerik:RadTextBox ID="rtbFileNameWoExt" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="155px" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </EmptyDataTemplate>
                        </telerik:RadDataForm>
                        <asp:EntityDataSource ID="edsReconciliationTaxSummary" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="MASTER_TAX_EXPORT_BATCHES" EntityTypeFilter="MASTER_TAX_EXPORT_BATCHES"
                            Where="it.MT_EXP_BCH_ID=@MT_EXP_BCH_ID">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfMtExpBchID" DbType="Int32" PropertyName="Value"
                                    Name="MT_EXP_BCH_ID" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
        </td>
        <td>
            <asp:Button ID="btnSelExportBatch" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfMtExpBchID" runat="server" />
            <asp:HiddenField ID="hfFILENAME_WO_EXT" runat="server" />
            <asp:HiddenField ID="hfFILENAME" runat="server" />
            <asp:HiddenField ID="hfCallingFromMRTS" runat="server" Value="N" />
        </td>
    </tr>
</table>
