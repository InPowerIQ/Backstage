<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDepNetworks.ascx.vb"
    Inherits="Tools_ucDepNetworks" %>
<telerik:RadScriptBlock ID="rsbDepNetworks" runat="server">
    <script language="javascript" type="text/javascript">
        var DepNetEffVal = "N";
        var DepNetTermVal = "N"
        var DepNetTypClear = "Y"

        function rgDepNetworks_OnCommand(sender, args) {

            if (args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfDepNetPlnPartID.ClientID %>").value == "") {
                    alert("Please select Plan before adding Networks");
                    args.set_cancel(true);
                }
            }
        }

        function RcbDepNetwork_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["PlnId"] = document.getElementById("<%= hfDepNetPlnID.ClientID %>").value;
        }


        function rapDepNetEffDate_OnValueChanged(sender, args) {
            var DepNetEffDate = sender.get_selectedDate();
            var DepPlnEffDate = document.getElementById("<%= hfDepNetPlnEffDate.clientID%>").value
            var DepPlnPrtTermDate
            var DepPlnTermDate
            var DepNetTerm = $find(sender.get_id().replace("EFFECTIVE_DATE_rapDepNetEffDate_dateInput", "TERMINATION_DATE_rapDepNetTermDate")).get_selectedDate();
            var DepUserEdit = document.getElementById("<%= hfDepNetUserEdit.clientID%>").value;
            if (document.getElementById("<%= hfDepNetTermDate.clientID%>").value != "") {
                DepPlnPrtTermDate = new Date(document.getElementById("<%= hfDepNetTermDate.clientID%>").value).format("MM-dd-yyyy");
            }
            else {
                DepPlnPrtTermDate = ""
            }
            if (document.getElementById("<%= hfDepNetPlnDate.clientID%>").value != "") {
                DepPlnTermDate = document.getElementById("<%= hfDepNetPlnDate.clientID%>").value;
            }
            else {
                DepPlnTermDate = ""
            }

            if ((DepNetEffDate != "") || (DepNetEffDate != null)) {
                if (DepNetEffVal == "Y") {
                    DepNetEffVal = "N";
                    if (DepNetTerm != null) {
                        if ((new Date(DepNetTerm)) < (new Date(DepNetEffDate))) {

                            if (DepUserEdit == "FALSE") {
                                alert("Can not enter date out of range of plan.  Please contact administrator");
                                document.getElementById("<%= hfDepNetTermError.clientID%>").value = "Can not enter date out of range of plan.  Please contact administrator";

                            }

                            else {
                                if (DepUserEdit == "TRUE") {

                                    document.getElementById("<%= hfDepNetEffError.clientID %>").value = "";
                                    document.getElementById("<%= hfDepNetTermError.clientID%>").value = "";
                                }
                            }
                        }
                        else if ((new Date(DepNetEffDate)) < (new Date(DepPlnEffDate))) {

                            alert("The Network selection dates should be effective and termed with in the Participant dates");
                            document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"


                        }
                        else {
                            if (DepPlnPrtTermDate != "") {
                                if ((new Date(DepNetEffDate)) > (new Date(DepPlnPrtTermDate))) {
                                    alert("The Network selection dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"
                                }

                            }
                            else {
                                if ((new Date(DepNetEffDate)) > (new Date(DepPlnTermDate))) {
                                    alert("The Network selection dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"
                                }
                            }


                        }
                    }

                    else if ((new Date(DepNetEffDate)) < (new Date(DepPlnEffDate))) {

                        alert("The Network selection dates should be effective and termed with in the Participant dates");
                        document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"


                    }

                    else {
                        if (DepPlnPrtTermDate != "") {
                            if ((new Date(DepNetEffDate)) > (new Date(DepPlnPrtTermDate))) {
                                alert("The Network selection dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"
                            }

                        }
                        else {
                            if ((new Date(DepNetEffDate)) > (new Date(DepPlnTermDate))) {
                                alert("The Network selection dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfDepNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"
                            }
                        }


                    }


                }
            }

        }
        function rapDepNetEffDate_OnPopupOpening(sender, args) {
            DepNetEffVal = "Y";
            document.getElementById("<%= hfDepNetEffError.clientID %>").value = ""
        }
        function rapDepNetEffDate_OnKeyPress(sendr, args) {
            document.getElementById("<%= hfDepNetEffError.clientID %>").value = ""
            DepNetEffVal = "Y";
        }

        function rapDepNetTermDate_OnPopupOpening(sender, args) {
            DepNetTermVal = "Y"
            document.getElementById("<%= hfDepNetTermError.clientID%>").value = ""
        }
        function rapDepNetTermDate_OnKeyPress(sender, args) {
            DepNetTermVal = "Y"
            document.getElementById("<%= hfDepNetTermError.clientID%>").value = ""
        }
        function rapDepNetTermDate_OnValueChanged(sender, args) {
            var senderID = sender.get_id();
            var DepNetTermDate = sender.get_selectedDate();

            var DepNetEff = senderID.replace("TERMINATION_DATE_rapDepNetTermDate_dateInput", "EFFECTIVE_DATE_rapDepNetEffDate");
            var DepNetEffDate = $find(DepNetEff).get_selectedDate();
            var PlNID = document.getElementById("<%= hfDepNetPlnID.clientID%>").value;
            var plnEffDate = document.getElementById("<%= hfDepNetPlnEffDate.clientID%>").value;
            var PlnTermDate
            if (document.getElementById("<%= hfDepNetTermDate.clientID%>").value != "") {
                PlnTermDate = new Date(document.getElementById("<%= hfDepNetTermDate.clientID%>").value).format("MM-dd-yyyy");
            }
            else {
                PlnTermDate = ""
            }


            if (DepNetTermVal == "Y") {
                if (DepNetTermDate != null) {
                    wsBackStage.validate_emp_net_dates(DepNetTermDate.format("MM-dd-yyyy"), DepNetEffDate.format("MM-dd-yyyy"), new Date(plnEffDate).format("MM-dd-yyyy"), PlnTermDate, PlNID, validate_emp_net_datesSuccess, validate_emp_net_datesFailure);
                }
            }

            function validate_emp_net_datesSuccess(result) {
                if (result == "SUCCESS") {
                    DepNetTermVal = "N"
                    document.getElementById("<%= hfDepNetTermError.clientID%>").value = ""
                    document.getElementById("<%= hfDepNetEffError.clientID %>").value = ""
                }
                else {
                    alert(result);
                    DepNetTermVal = "N"
                    document.getElementById("<%= hfDepNetTermError.clientID%>").value = result;

                }

            }
            function validate_emp_net_datesFailure(result) {
                alert(result.get_message());
            }
        }


        function DepNetworkInsert_Click(sender) {
            var DepNetWork = $find("<%= rgDepNetworks.ClientID %>");
            DepNetTypClear = "N"
            var HfDepNetplanId = document.getElementById("<%= hfDepNetPlnPartID.ClientID%>").value;
            if (HfDepNetplanId == "") {
                alert("Please select Plan before adding Networks");
                return false;
            }
            else {
                DepNetWork.get_batchEditingManager().addNewRecord(DepNetWork.get_masterTableView());
            }

            return false;
        }
        function DepNetSave_Click(sender) {
            var DepNetWorkGrid = $find("<%= rgDepNetworks.ClientID %>");
            var DepEffError = document.getElementById("<%= hfDepNetEffError.clientID %>").value;
            var DepTermError = document.getElementById("<%= hfDepNetTermError.clientID %>").value;

            if (DepTermError != "") {
                alert(DepTermError);
            }
            else if (DepEffError != "") {
                alert(DepEffError);
            }
            else {
                DepNetWorkGrid.get_batchEditingManager().saveChanges(DepNetWorkGrid.get_masterTableView());
            }
            return false;
        }

        function rgDepNetworks_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() === "PLN_NET_ID") {
                var PlnCell = args.get_cell();
                var PlnEnrTrm = $telerik.findControl(PlnCell, "RcbDepNetwork")

                if (PlnEnrTrm != null) {
                    if (DepNetTypClear == "N") {
                        PlnEnrTrm.clearSelection();
                        DepNetTypClear = "Y"
                    }


                }
            }
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            if ($telerik.findElement(args.get_cell(), "divInsDepNet") != null) {

                if (sender.MasterTableView._dataItems.length == 1) {
                    NetDivCount = 1;
                }
                else {
                    NetDivCount = 2;
                }

                if (NetDivCount == 1) {
                    $telerik.findElement(args.get_cell(), "divInsDepNet").style.padding = "18px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divInsDepNet").style.padding = "1px 1px 1px 1px";
                }

            }
        }
        function rgDepNetworks_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgDepNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }

        function RcbDepNetwork_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function cvDepNetwork_ClientValidationFunction(sender, args) {
            var RcbDepNetwork = $find(sender.id.replace("cvDepNetwork", "RcbDepNetwork"));
            if (RcbDepNetwork.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function ibCancelChanges_OnClientClick(sender) {
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblDepNetworks" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgDepNetworks" runat="server" CellSpacing="0" DataSourceID="edsDepNetworks"
                GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                Width="100%">
                <ClientSettings>
                    <ClientEvents OnCommand="rgDepNetworks_OnCommand" OnBatchEditOpened="rgDepNetworks_OnBatchEditOpened"
                        OnGridCreated="" OnBatchEditClosed="rgDepNetworks_OnBatchEditClosed" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PRT_NET_ID, PLN_NET_ID"
                    DataSourceID="edsDepNetworks" EditMode="Batch" BatchEditingSettings-EditType="row"
                    AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                    BatchEditingSettings-OpenEditingEvent="MouseUp">
                    <CommandItemSettings AddNewRecordText="Add Networks" RefreshText="" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return DepNetworkInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Networks" OnClientClick="return DepNetworkInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return DepNetSave_Click(this);" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return DepNetSave_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLN_NET_ID" DataType="System.Int32" FilterControlAltText="Filter PLN_NET_ID column"
                            HeaderText="Network" SortExpression="PLN_NET_ID" UniqueName="PLN_NET_ID">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditNetwork" runat="server" Text='<%# Eval("PLAN_PROVIDER_NETWORKS.PARTIES.PTY_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <div id="divInsDepNet" runat="server" style="table-layout: fixed">
                                    <telerik:RadComboBox ID="RcbDepNetwork" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                        Filter="StartsWith" EnableLoadOnDemand="true" TabIndex="41" Width="100px" AllowCustomText="true"
                                        OnClientItemsRequesting="RcbDepNetwork_OnClientItemsRequesting" AutoPostBack="false"
                                        OnClientKeyPressing="RcbDepNetwork_OnClientKeyPressing">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetNetworks">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblNetworkImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDepNetwork" runat="server" ControlToValidate="RcbDepNetwork"
                                        ErrorMessage="Please select Network" Display="Dynamic" ForeColor="Red" ValidationGroup="vgNetwork"></asp:RequiredFieldValidator>
                                    <asp:CustomValidator ID="cvDepNetwork" runat="server" ControlToValidate="RcbDepNetwork"
                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select valid Network "
                                        ValidationGroup="vgNetwork" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvDepNetwork_ClientValidationFunction"></asp:CustomValidator>
                                </div>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepNetwork" runat="server" Text='<%# Eval("PLAN_PROVIDER_NETWORKS.PARTIES.PTY_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="32%" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="32%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rapDepNetEffDate" runat="server" MinDate="01-01-1800"
                                    MaxDate="01-01-3000" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                    <DateInput ID="diNetEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="42">
                                        <ClientEvents OnValueChanged="rapDepNetEffDate_OnValueChanged" OnKeyPress="rapDepNetEffDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rapDepNetEffDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffDateImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br>
                                <asp:RequiredFieldValidator ID="rfvDepNetwork" runat="server" ControlToValidate="rapDepNetEffDate"
                                    Display="Dynamic" ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="vgNetwork"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rapDepNetTermDate" runat="server" MinDate="01-01-1800"
                                    MaxDate="01-01-3000" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100%">
                                    <DateInput ID="diDepNetTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="43">
                                        <ClientEvents OnValueChanged="rapDepNetTermDate_OnValueChanged" OnKeyPress="rapDepNetTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rapDepNetTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepNetTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                            UniqueName="DeleteCommandColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsDepNetworks" runat="server" ConnectionString="name=EnrollPartyEntities"
                DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PART_PROVIDER_NETWORKS"
                OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC,it.PRT_NET_ID DESC"
                Include="PLAN_PROVIDER_NETWORKS.PARTIES" Where="it.PLN_PRT_ID=@PLN_PRT_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfDepNetPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        DefaultValue="0" PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfDepNetPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfDepNetPlnPartID" runat="server" />
<asp:HiddenField ID="hfDepNetPlnID" runat="server" />
<asp:HiddenField ID="hfDepNetPlnEffDate" runat="server" />
<asp:HiddenField ID="hfDepNetEffError" runat="server" />
<asp:HiddenField ID="hfDepNetTermDate" runat="server" />
<asp:HiddenField ID="hfDepNetTermError" runat="server" />
<asp:HiddenField ID="hfDepNetPlnDate" runat="server" />
<asp:HiddenField ID="hfDepNetUserEdit" runat="server" />
