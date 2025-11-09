<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucLocations.ascx.vb"
    Inherits="Tools_ucLocations" %>
<table id="tblLocations" cellpadding="0" cellspacing="0" runat="server" width="100%"
    style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgLocations" runat="server" CellSpacing="0" DataSourceID="edsLocation"
                GridLines="None" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <ClientEvents OnCommand="rgLocations_OnCommand" OnBatchEditOpened="rgLocations_OnBatchEditOpened"
                        OnBatchEditClosed="rgLocations_OnBatchEditClosed" OnGridCreated="rgLocations_OnGridCreated" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PRT_LOC_ID,REP_LOC_ID"
                    ClientDataKeyNames="TERMINATION_DATE" DataSourceID="edsLocation" EditMode="Batch"
                    BatchEditingSettings-EditType="row" BatchEditingSettings-OpenEditingEvent="MouseUp">
                    <CommandItemSettings AddNewRecordText="Add Location" RefreshText="" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return LocInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Location" OnClientClick="return LocInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return LocationSave_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return LocationSave_Click(this)"></asp:LinkButton>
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
                        <telerik:GridTemplateColumn DataField="REP_LOC_ID" DataType="System.Int32" FilterControlAltText="Filter REP_LOC_ID column"
                            HeaderText="Location" SortExpression="REP_LOC_ID" UniqueName="REP_LOC_ID">
                            <InsertItemTemplate>
                                <div id="divInsLoc" runat="server" style="table-layout: fixed">
                                    <telerik:RadComboBox ID="rcbLocation" runat="server" DropDownWidth="310px" Width="100px"
                                        Filter="StartsWith" TabIndex="21" EmptyMessage="Select" HighlightTemplatedItems="true"
                                        OnClientKeyPressing="rcbLocation_OnClientKeyPressing" MarkFirstMatch="true" AppendDataBoundItems="true"
                                        AllowCustomText="true" Height="250px">
                                        <HeaderTemplate>
                                            <table width="300px">
                                                <tr>
                                                    <td align="left" style="width: 110px">
                                                        <asp:Label ID="lblHdrLoc" runat="server" Text="Location"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 190px">
                                                        <asp:Label ID="lblHdrLocCode" runat="server" Text="Rep Loc Code"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table width="300px">
                                                <tr>
                                                    <td align="left" style="width: 110px">
                                                        <asp:Label ID="lblLoc" runat="server" Text='<%# Eval("REP_LOC_CODE") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 190px">
                                                        <asp:Label ID="lblrepLoc" runat="server" Text='<%# Eval("LOCATION") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblLocImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvlocation" runat="server" ControlToValidate="rcbLocation"
                                        Display="Dynamic" ErrorMessage="Please select Location" ForeColor="Red" ValidationGroup="vgLocation"></asp:RequiredFieldValidator>
                                    <asp:CustomValidator ID="cvlocation" runat="server" ControlToValidate="rcbLocation"
                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Valid Location"
                                        ValidationGroup="vgLocation" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvlocation_ClientValidationFunction"></asp:CustomValidator>
                                </div>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblLocation" runat="server" Text='<%# Eval("LEVEL_REP_LOC.REP_LOC_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="32%" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="32%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpLocEffDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="22">
                                        <ClientEvents OnValueChanged="rdpLocEffDate_OnValueChanged" OnKeyPress="rdpLocEffDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpLocEffDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpLocEffDate"
                                    Display="Dynamic" ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="vgLocations"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="26%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpLocTermDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    Width="110px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                    <DateInput ID="ditermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="23" Width="110px">
                                        <ClientEvents OnValueChanged="rdpLocTermDate_OnValueChanged" OnKeyPress="rdpLocTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpLocTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                            UniqueName="DeleteCommandColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsLocation" runat="server" ConnectionString="name=EmploymentEntities"
                DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PART_REPORTING_LOCATIONS"
                Include="LEVEL_REP_LOC" Where="it.PLN_PRT_ID=@PLN_PRT_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfLocPlnPrtID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfLocPlnPrtID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsReporting" runat="server" ConnectionString="name=EmploymentEntities"
                DefaultContainerName="EmploymentEntities" EnableFlattening="False" EntitySetName="LEVEL_REP_LOC"
                Where="it.GRP_ID=@P_GRP_ID" OrderBy="it.REP_LOC_CODE ASC">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfLocGrpID" Name="P_GRP_ID" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
        </td>
    </tr>
</table>
<telerik:RadScriptBlock ID="rsblocatioms" runat="server">
    <script language="javascript" type="text/javascript">
        locCmd = ""
        var LocValFlag = "N"
        var EffFlag = "N";
        function ucLocations() {
            $find("<%=rgLocations.clientID%>").get_masterTableView().rebind();
        }

        function cvlocation_ClientValidationFunction(sender, args) {
            var rcbLocation = $find(sender.id.replace("cvlocation", "rcbLocation"));
            if (rcbLocation.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function rgLocations_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (130 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (130 * 0.67) + "px";
            }
        }

        function ibCancelChanges_OnClientClick(sender) {
        }
        function rdpLocEffDate_OnValueChanged(sender, args) {

            var LocEffDate = sender.get_selectedDate();
            var LocTermDate = $find(sender.get_id().replace("EFFECTIVE_DATE_rdpLocEffDate_dateInput", "TERMINATION_DATE_rdpLocTermDate")).get_selectedDate();
            var LocPlnPrtEffDate = document.getElementById("<%= hfLocPlnPrtEffDate.clientID%>").value

            var LocPlnPrtTermDate
            var LocPlnTermDate
            var LocUserEdit = document.getElementById("<%= hfLocUserEdit.clientID%>").value;

            if (document.getElementById("<%= hfLocPlnPrtTermDate.clientID%>").value != "") {
                LocPlnPrtTermDate = document.getElementById("<%= hfLocPlnPrtTermDate.clientID%>").value
            }
            else {
                LocPlnPrtTermDate = ""
            }
            if (document.getElementById("<%= hfLocPlnTermDate.clientID%>").value != "") {
                LocPlnTermDate = new Date(document.getElementById("<%= hfLocPlnTermDate.clientID%>").value).format("MM-dd-yyyy")
            }
            else {
                LocPlnTermDate = ""
            }
            if ((LocEffDate != "") || (LocEffDate != null)) {
                if (EffFlag == "Y") {
                    EffFlag = "N";
                    if (LocTermDate != null) {

                        if ((new Date(LocTermDate)) < (new Date(LocEffDate))) {
                            if (LocUserEdit == "FALSE") {
                                alert("Can not enter date out of range of plan.  Please contact administrator");
                                document.getElementById("<%= hfLocEffError.clientID %>").value = "Can not enter date out of range of plan.  Please contact administrator";

                            }

                            else {
                                if (LocUserEdit == "TRUE") {
                                    document.getElementById("<%= hfLocTermError.clientID %>").value = "";
                                    document.getElementById("<%= hfLocEffError.clientID %>").value = "";
                                }
                            }
                        }
                        else if ((new Date(LocEffDate)) < (new Date(LocPlnPrtEffDate))) {
                            alert("The Reporting location dates should be effective and termed with in the Participant dates");
                            document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                        }
                        else {
                            if (LocPlnPrtTermDate != "") {
                                if ((new Date(LocEffDate)) > (new Date(LocPlnPrtTermDate))) {

                                    alert("The Reporting location dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                                }
                            }
                            else {
                                if ((new Date(LocEffDate)) > (new Date(LocPlnTermDate))) {

                                    alert("The Reporting location dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                                }
                            }
                        }
                    }

                    else if ((new Date(LocEffDate)) < (new Date(LocPlnPrtEffDate))) {
                        alert("The Reporting location dates should be effective and termed with in the Participant dates");
                        document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                    }
                    else {
                        if (LocPlnPrtTermDate != "") {
                            if ((new Date(LocEffDate)) > (new Date(LocPlnPrtTermDate))) {
                                alert("The Reporting location dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                            }
                        }
                        else {
                            if ((new Date(LocEffDate)) > (new Date(LocPlnTermDate))) {
                                alert("The Reporting location dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfLocEffError.clientID %>").value = "The Reporting location dates should be effective and termed with in the Participant dates"

                            }
                        }
                    }
                }
            }
        }
        function rdpLocEffDate_OnPopupOpening(sender, args) {

            EffFlag = "Y"
            document.getElementById("<%= hfLocEffError.clientID %>").value = ""
        }
        function rdpLocEffDate_OnKeyPress(sendr, args) {

            document.getElementById("<%= hfLocEffError.clientID %>").value = ""
            EffFlag = "Y"
        }


        function ucLocationEffDate(PlnEffDate) {

            document.getElementById("<%= hfLocPlnPrtEffDate.clientID%>").value = PlnEffDate
        }
        function ucLocationTermDate(PlnTermDate) {
            document.getElementById("<%= hfLocPlnPrtTermDate.clientID%>").value = PlnTermDate;
        }
        function ucLocationPlnId(PlnID) {
            document.getElementById("<%= hfLocPlnId.clientID%>").value = PlnID
        }
        function rgLocations_OnCommand(sender, args) {

            var Location = $find("<%=rgLocations.clientID%>");

        }
        function rdpLocTermDate_OnPopupOpening(sender, args) {
            LocValFlag = "Y"
            document.getElementById("<%= hfLocTermError.clientID%>").value = ""
        }
        function rdpLocTermDate_OnKeyPress(sender, args) {
            LocValFlag = "Y"
            document.getElementById("<%= hfLocTermError.clientID%>").value = ""
        }
        function rdpLocTermDate_OnValueChanged(sender, args) {
            var senderID = sender.get_id();
            var LocTermDate = sender.get_selectedDate();

            var LocEff = senderID.replace("TERMINATION_DATE_rdpLocTermDate", "EFFECTIVE_DATE_rdpLocEffDate");
            var LocEffDate = $find(LocEff).get_selectedDate();
            var PlNID = document.getElementById("<%= hfLocPlnId.clientID%>").value;
            var plnEffDate = document.getElementById("<%= hfLocPlnPrtEffDate.clientID%>").value;
            var PlnTermDate
            if (document.getElementById("<%= hfLocPlnPrtTermDate.clientID%>").value != "") {
                PlnTermDate = new Date(document.getElementById("<%= hfLocPlnPrtTermDate.clientID%>").value).format("MM-dd-yyyy")
            }
            else {
                PlnTermDate = ""
            }


            if (LocValFlag == "Y") {
                if (LocTermDate != null) {
                    wsBackStage.validate_rep_loc_dates(LocTermDate.format("MM-dd-yyyy"), LocEffDate.format("MM-dd-yyyy"), new Date(plnEffDate).format("MM-dd-yyyy"), PlnTermDate, PlNID, validate_rep_loc_datesSuccess, validate_rep_loc_datesFailure);
                }
            }

            function validate_rep_loc_datesSuccess(result) {
                if (result == "SUCCESS") {
                    LocValFlag = "N"
                    document.getElementById("<%= hfLocTermError.clientID%>").value = ""
                    document.getElementById("<%= hfLocEffError.clientID %>").value = ""
                }
                else {
                    alert(result);
                    LocValFlag = "N"
                    document.getElementById("<%= hfLocTermError.clientID%>").value = result;
                }
            }
            function validate_rep_loc_datesFailure(result) {
                alert(result.get_message());
            }
        }


        function rgLocations_OnCommand(sender, args) {


        }
        var locDivount
        function rgLocations_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgLocations.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgLocations.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgLocations.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }
            rgLocations_OnGridCreated(sender, '')

            if ($telerik.findElement(args.get_cell(), "divInsLoc") != null) {

                if (sender.MasterTableView._dataItems.length == 1) {
                    locDivount = 1;
                }
                else {
                    locDivount = 2;
                }

                if (locDivount == 1) {
                    $telerik.findElement(args.get_cell(), "divInsLoc").style.padding = "14px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divInsLoc").style.padding = "1px 1px 1px 1px";
                }

            }

        }
        function rgLocations_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgLocations.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgLocations.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgLocations.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }

        function rcbLocation_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfLocPlnPrtID" runat="server" />
<asp:HiddenField ID="hfLocGrpID" runat="server" />
<asp:HiddenField ID="hfLocPlnPrtEffDate" runat="server" />
<asp:HiddenField ID="hfLocPlnPrtTermDate" runat="server" />
<asp:HiddenField ID="hfLocPlnId" runat="server" />
<asp:HiddenField ID="hfLocEffError" runat="server" />
<asp:HiddenField ID="hfLocPlnTermDate" runat="server" />
<asp:HiddenField ID="hfLocUserEdit" runat="server" />
<asp:HiddenField ID="hfLocTermError" runat="server" />
