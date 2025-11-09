<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucNetworks.ascx.vb" Inherits="Tools_ucNetworks" %>
<table id="tblDepNetworks" runat="server" width="100%" cellspacing="0" cellpadding="0"
    style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgNetworks" runat="server" DataSourceID="edsNetworks" GridLines="None"
                AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                Width="100%">
                <ValidationSettings ValidationGroup="vgNetwork" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <ClientEvents OnBatchEditOpened="rgNetworks_OnBatchEditOpened" OnBatchEditClosed="rgNetworks_OnBatchEditClosed"
                        OnGridCreated="rgNetworks_OnGridCreated" OnBatchEditClosing="rgNetworks_OnBatchEditClosing" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PRT_NET_ID, PLN_NET_ID"
                    DataSourceID="edsNetworks" EditMode="Batch" BatchEditingSettings-EditType="row"
                    BatchEditingSettings-OpenEditingEvent="MouseUp">
                    <CommandItemSettings AddNewRecordText="Add Networks" RefreshText="" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width:20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return NetInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Network" OnClientClick="return NetInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return NetWorkSave_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return NetWorkSave_Click(this)"></asp:LinkButton>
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
                                <div id="divInsNet" runat="server" style="table-layout: fixed">
                                    <telerik:RadComboBox ID="RcbNetwork" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                        EnableLoadOnDemand="true" TabIndex="31" Width="100px" Filter="StartsWith" OnClientItemsRequesting="RcbNetwork_OnClientItemsRequesting"
                                        OnClientKeyPressing="RcbNetwork_OnClientKeyPressing" OnClientDropDownOpened="RcbNetwork_OnClientDropDownOpening"
                                        OnClientDropDownClosed="RcbNetwork_OnClientDropDownClosed" OnClientItemsRequested="RcbNetwork_OnClientItemsRequested"
                                        AutoPostBack="false">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetNetworks">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblNetworkImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvNetwork" runat="server" ControlToValidate="RcbNetwork"
                                        ErrorMessage="Please select Network" Display="Dynamic" ForeColor="Red" ValidationGroup="vgNetwork"></asp:RequiredFieldValidator>
                                    <asp:CustomValidator ID="cvNetwork" runat="server" ControlToValidate="RcbNetwork"
                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select valid Network"
                                        ValidationGroup="vgNetwork" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvNetwork_ClientValidationFunction"></asp:CustomValidator>
                                </div>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblNetwork" runat="server" Text='<%# Eval("PLAN_PROVIDER_NETWORKS.PARTIES.PTY_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="32%" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="32%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rapNetEffDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                    <DateInput ID="diNetEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="32">
                                        <ClientEvents OnValueChanged="rapNetEffDate_OnValueChanged" OnKeyPress="rapNetEffDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rapNetEffDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffDateImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br>
                                <asp:RequiredFieldValidator ID="rfvNetwork" runat="server" ControlToValidate="rapNetEffDate"
                                    Display="Dynamic" ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="vgNetwork"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rapNetTermDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                    <DateInput ID="diNetTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="33">
                                        <ClientEvents OnValueChanged="rapNetTermDate_OnValueChanged" OnKeyPress="rapNetTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rapNetTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblNetTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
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
            <asp:EntityDataSource ID="edsNetworks" runat="server" ConnectionString="name=EnrollPartyEntities"
                DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PART_PROVIDER_NETWORKS"
                Include="PLAN_PROVIDER_NETWORKS.PARTIES" Where="it.PLN_PRT_ID=@PLN_PRT_ID" OrderBy="it.EFFECTIVE_DATE DESC ,it.TERMINATION_DATE DESC, it.PRT_NET_ID DESC">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfNetPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfNetPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rgNetworks" Name="PLN_NET_ID" DbType="Int32" PropertyName="SelectedValues['PLN_NET_ID']" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfNetPlnPartID" runat="server" />
<asp:HiddenField ID="hfNetPlnID" runat="server" />
<asp:HiddenField ID="hfNetEffDate" runat="server" />
<asp:HiddenField ID="hfNetPlnPrtTermDate" runat="server" />
<asp:HiddenField ID="hfNetTermError" runat="server" />
<asp:HiddenField ID="hfNetEffError" runat="server" />
<asp:HiddenField ID="hfNetUserEdit" runat="server" />
<asp:HiddenField ID="hfNetPlnTermDate" runat="server" />
<telerik:RadScriptBlock ID="rdbPlanDetails" runat="server">
    <script language="javascript" type="text/javascript">
        var NetValFlag = "Y"
        var NetEffVal
        function ucNetwork(plnID) {
            document.getElementById("<%=hfNetPlnID.ClientID %>").value = plnID;
        }

        function cvNetwork_ClientValidationFunction(sender, args) {
            var rcbNetwork = $find(sender.id.replace("cvNetwork", "RcbNetwork"));
            if (rcbNetwork.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function RcbNetwork_OnClientDropDownOpening(sender, args) {

            //  sender.requestItems();

        }

        function ibCancelChanges_OnClientClick(sender, args) {
        }
        function RcbNetwork_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["PlnId"] = document.getElementById("<%= hfNetPlnID.ClientID %>").value;
        }

        function RcbNetwork_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("network"));
                }
            }
        }

        function RcbNetwork_OnClientDropDownClosed(sender, args) {
            if (sender.get_selectedItem() != null) {
                var plnSetvalue = sender.get_selectedItem().get_attributes().getAttribute("network")

                sender.set_text(plnSetvalue);

            }
        }

        function RcbNetwork_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {
                        item.set_selected(true);
                        item.select();
                    }
                    sender.commitChanges();
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (alertFlag == "YES") {
                        alertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Problem in getting Ne. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function ucNetWorkEffDate(EffDate) {
            document.getElementById("<%= hfNetEffDate.clientID%>").value = EffDate;

        }
        function ucNetWorkTermDate(TermDate) {
            document.getElementById("<%= hfNetPlnPrtTermDate.clientID%>").value = TermDate;
        }
        function rgNetworks_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (130 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (130 * 0.67) + "px";
            }
        }
        var NetDivCount
        var CurrentRow
        function rgNetworks_OnBatchEditOpened(sender, args) {

            if (args.get_columnUniqueName() === "PLN_NET_ID") {
                var PlnCell = args.get_cell();
                var PlnEnrTrm = $telerik.findControl(PlnCell, "RcbNetwork")

                if (PlnEnrTrm != null) {
                    if (NetTypClear == "N") {
                        PlnEnrTrm.clearSelection();
                        NetTypClear = "Y"
                    }


                }
                if ($telerik.findElement(args.get_cell(), "divInsNet") != null) {

                    if (sender.MasterTableView._dataItems.length == 1) {
                        NetDivCount = 1;
                    }
                    else {
                        NetDivCount = 2;
                    }

                    if (NetDivCount == 1) {
                        $telerik.findElement(args.get_cell(), "divInsNet").style.padding = "16px 1px 1px 1px";
                    }
                    else {
                        $telerik.findElement(args.get_cell(), "divInsNet").style.padding = "1px 1px 1px 1px";
                    }

                }
            }
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgNetworks.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgNetworks.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }
            rgNetworks_OnGridCreated(sender, '')

        }

        function rgNetworks_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgNetworks.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgNetworks.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgNetworks.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }


        }


        function rapNetEffDate_OnValueChanged(sender, args) {
            var NetEffDate = sender.get_selectedDate();
            var PlnEffDate = document.getElementById("<%= hfNetEffDate.clientID%>").value
            var NetuserEdit = document.getElementById("<%= hfNetUserEdit.clientID%>").value
            var NetPlnPrtTermDate
            var NetPlnTermdate
            var NetTermDate = $find(sender.get_id().replace("EFFECTIVE_DATE_rapNetEffDate_dateInput", "TERMINATION_DATE_rapNetTermDate")).get_selectedDate();
            var DepUserEdit = document.getElementById("<%= hfNetUserEdit.clientID%>").value;
            if (document.getElementById("<%= hfNetPlnPrtTermDate.clientID%>").value != "") {
                NetPlnPrtTermDate = new Date(document.getElementById("<%= hfNetPlnPrtTermDate.clientID%>").value).format("MM-dd-yyyy");
            }
            else {
                NetPlnPrtTermDate = ""
            }
            if (document.getElementById("<%= hfNetPlnTermDate.clientID%>").value != "") {
                NetPlnTermdate = document.getElementById("<%= hfNetPlnTermDate.clientID%>").value;
            }
            else {
                NetPlnTermdate = ""
            }


            if ((NetEffDate != "") || (NetEffDate != null)) {
                if (NetEffVal == "Y") {
                    NetEffVal = "N";
                    if (NetTermDate != null) {
                        if ((new Date(NetTermDate)) < (new Date(NetEffDate))) {
                            if (NetuserEdit == "FALSE") {
                                alert("Can not enter date out of range of plan.  Please contact administrator");
                                document.getElementById("<%= hfNetEffError.clientID%>").value = "Can not enter date out of range of plan.  Please contact administrator";

                            }

                            else {
                                if (NetuserEdit == "TRUE") {
                                    document.getElementById("<%= hfNetTermError.clientID %>").value = "";
                                    document.getElementById("<%= hfNetEffError.clientID%>").value = "";
                                }
                            }
                        }
                        else if ((new Date(NetEffDate)) < (new Date(PlnEffDate))) {
                            alert("The Network selection dates should be effective and termed with in the Participant dates");
                            document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                        }
                        else {
                            if (NetPlnPrtTermDate != "") {
                                if ((new Date(NetEffDate)) > (new Date(NetPlnPrtTermDate))) {
                                    alert("The Network selection dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                                }

                            }
                            else {
                                if ((new Date(NetEffDate)) > (new Date(NetPlnTermdate))) {
                                    alert("The Network selection dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                                }
                            }


                        }
                    }
                    else if ((new Date(NetEffDate)) < (new Date(PlnEffDate))) {
                        alert("The Network selection dates should be effective and termed with in the Participant dates");
                        document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                    }
                    else {
                        if (NetPlnPrtTermDate != "") {
                            if ((new Date(NetEffDate)) > (new Date(NetPlnPrtTermDate))) {
                                alert("The Network selection dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                            }

                        }
                        else {
                            if ((new Date(NetEffDate)) > (new Date(NetPlnTermdate))) {
                                alert("The Network selection dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfNetEffError.clientID %>").value = "The Network selection dates should be effective and termed with in the Participant dates"

                            }
                        }


                    }

                }
            }
        }
        function rapNetEffDate_OnPopupOpening(sender, args) {
            NetEffVal = "Y";
            document.getElementById("<%= hfNetEffError.clientID %>").value = ""
        }
        function rapNetEffDate_OnKeyPress(sendr, args) {
            document.getElementById("<%= hfNetEffError.clientID %>").value = ""
            NetEffVal = "Y";
        }
        function rapNetTermDate_OnPopupOpening(sender, args) {
            NetValFlag = "Y"
            document.getElementById("<%= hfNetTermError.clientID%>").value = ""
        }
        function rapNetTermDate_OnKeyPress(sender, args) {
            NetValFlag = "Y"
            document.getElementById("<%= hfNetTermError.clientID%>").value = ""
        }
        function rapNetTermDate_OnValueChanged(sender, args) {
            debugger
            var senderID = sender.get_id();
            var NetTermDate = sender.get_selectedDate();
            if (sender.get_selectedDate() != null) {

                var NetEff = senderID.replace("TERMINATION_DATE_rapNetTermDate", "EFFECTIVE_DATE_rapNetEffDate");
                var NetEffDate = $find(NetEff).get_selectedDate();
                var PlNID = document.getElementById("<%= hfNetPlnID.clientID%>").value;
                var plnEffDate = document.getElementById("<%= hfNetEffDate.clientID%>").value;
                var PlnTermDate
                if (document.getElementById("<%= hfNetPlnPrtTermDate.clientID%>").value != "") {
                    PlnTermDate = new Date(document.getElementById("<%= hfNetPlnPrtTermDate.clientID%>").value).format("MM-dd-yyyy");
                }
                else {
                    PlnTermDate = ""
                }

                if (NetValFlag == "Y") {
                    if (NetTermDate != null) {
                        wsBackStage.validate_emp_net_dates(NetTermDate.format("MM-dd-yyyy"), NetEffDate.format("MM-dd-yyyy"), new Date(plnEffDate).format("MM-dd-yyyy"), PlnTermDate, PlNID, validate_emp_net_datesSuccess, validate_emp_net_datesFailure);
                        return false
                    }

                }

                function validate_emp_net_datesSuccess(result) {
                    if (result == "SUCCESS") {
                        NetValFlag = "N"
                        document.getElementById("<%= hfNetTermError.clientID%>").value = ""
                        document.getElementById("<%= hfNetEffError.clientID %>").value = ""
                    }
                    else {
                        alert(result);
                        NetValFlag = "N"
                        document.getElementById("<%= hfNetTermError.clientID%>").value = result;

                    }

                }
                function validate_emp_net_datesFailure(result) {
                    alert(result.get_message());
                }
            }
            else {
                sender.set_selectedDate(null);
            }
        }

        function rgNetworks_OnBatchEditClosing(sender, args) {

            if (args.get_columnUniqueName() === "PLN_NET_ID") {

            }
        }
    </script>
</telerik:RadScriptBlock>
