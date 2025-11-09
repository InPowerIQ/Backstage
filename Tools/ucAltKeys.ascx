<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAltKeys.ascx.vb" Inherits="Tools_ucAltKeys" %>
<telerik:RadScriptBlock ID="rsbAltKeys" runat="server">
    <script language="javascript" type="text/javascript">

        var alertFlag = "YES";
        var AltKeysCombo = "Y";
        var ObjValCombo = "Y";
        var ObjClsName = '';

        function rgAltKeys_OnGridCreated(sender, args) {
            var BrowserWinHeight;
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                BrowserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                BrowserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                BrowserWinHeight = document.body.clientHeight;
            }

            var provdecidedHt = BrowserWinHeight - 320;
            var scrollArea = $find("<%= rgAltKeys.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (provdecidedHt < 50)
                provdecidedHt = 50;

            if (scrollArea != null) {

                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if ($find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgAltKeys_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME") {
                if (args.get_row().id.indexOf("-") != -1) {
                    for (var i = 0; i < $find('<%= rgAltKeys.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                        var row = $find('<%= rgAltKeys.ClientID%>').get_masterTableView().get_dataItems()[i];
                        if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find('<%= rgAltKeys.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "AltKeyDeletecolumn").style.visibility = "hidden";
                        else
                            break;
                    }
                }

                var AltKeyCell = args.get_cell();
                var rcbName = $telerik.findControl(AltKeyCell, "rcbName");
                if (rcbName != null) {
                    if (AltKeysCombo == "N") {
                        rcbName.clearSelection();
                        AltKeysCombo = "Y"
                    }
                }
            }

            if (args.get_columnUniqueName() == "OBJECT_CLASS_VALUES.OBJ_CLS_VALUE") {
                var AltKeyCell = args.get_cell();
                var rcbValue = $telerik.findControl(AltKeyCell, "rcbValue");
                if (rcbValue != null) {
                    if (ObjValCombo == "N") {
                        rcbValue.get_items().clear();
                        rcbValue.clearSelection();
                        ObjValCombo = "Y"
                    }
                }
            }
        }

        function rgAltKeys_OnBatchEditClosed(sender, args) {
            if (args.get_columnUniqueName() == "OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME") {
                if (args.get_row().id.indexOf("-") != -1) {
                    for (var i = 0; i < $find('<%= rgAltKeys.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                        var row = $find('<%= rgAltKeys.ClientID%>').get_masterTableView().get_dataItems()[i];
                        if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find('<%= rgAltKeys.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "AltKeyDeletecolumn").style.visibility = "";
                        else
                            break;
                    }
                }
            }
        }

        function rgAltKeys_OnCommand(sender, args) {
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgAltKeys")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Reporting Location Changes");
                    args.set_cancel(true);
                }
                else if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Plan Changes");
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgAltKeys")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelUpdate") {
                Page_BlockSubmit = false;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function lnkAddRcd_OnClientClick(sender) {
            var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");

            if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Reporting Location Changes");
                return false;
            }
            else if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Plan Changes");
                return false;
            }
            else if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfAltKeyContextValue.ClientID %>").value == "") || (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please select a Location or save if this is a new Location");
                return false;
            }
            else if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfAltKeyContextValue.ClientID %>").value == "") || (document.getElementById("<%= hfAltKeyInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please select a Plan or save if this is a new Plan");
                return false;
            }
            else if ((document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "PTY_ID") && (document.getElementById("<%= hfAltKeyContextValue.ClientID %>").value == "")) {
                alert("Please select a Party or save if this is a new Party ");
                return false;
            }
            else {
                AltKeysCombo = "N";
                ObjValCombo = "N";
                rgAltKeys.get_batchEditingManager().addNewRecord(rgAltKeys.get_masterTableView());
                var rdpAltKyEffDate = $telerik.findControl(document, "rdpAltKyEffDate");
                rgAltKeys_OnGridCreated(rgAltKeys, '');

                if (document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "REP_LOC_ID") {
                    rdpAltKyEffDate.set_selectedDate(new Date);
                }
                else if (document.getElementById("<%= hfAltKeyContextID.ClientID %>").value == "PLN_ID") {
                    if (document.getElementById("<%= hfAltEffDate.ClientID %>").value != "") {
                        var PlneffDate = new Date(document.getElementById("<%= hfAltEffDate.ClientID %>").value);
                        rdpAltKyEffDate.set_selectedDate(PlneffDate);
                    }
                }
                return false;
            }
        }

        function rcbComboBox_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbName_OnClientSelectedIndexChanged(sender, args) {
            if (ObjClsName != sender.get_value()) {
                ObjClsName = sender.get_value();
                document.getElementById("<%= hfAltKeyValue.ClientID %>").value = sender.get_value();
                var rcbValue = $find(sender.get_id().replace("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME_Insert_rcbName", "OBJECT_CLASS_VALUES.OBJ_CLS_VALUE_Insert_rcbValue"));
                rcbValue.clearSelection();
                rcbValue.get_items().clear();
            }
        }

        function rcbValue_OnClientItemsRequesting(sender, args) {
            args.get_context()["obj_cls_id"] = document.getElementById("<%= hfAltKeyValue.ClientID %>").value;
        }

        function rcbValue_OnClientDropDownOpened(sender, args) {
            sender.requestItems();
        }

        function rcbValue_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    sender.trackChanges();
                    if (item != null) {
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
                            alert("Problem in getting Alt Key Value. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbValue_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                sender.set_value(sender.get_selectedItem().get_value());
            }
        }

        function ibSaveChanges_OnClientClick(sender) {
            var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
            var rgAltKeyChanges = rgAltKeys.get_batchEditingManager().hasChanges(rgAltKeys.get_masterTableView());
            if (rgAltKeyChanges == true) {
                rgAltKeys.get_batchEditingManager().saveChanges(rgAltKeys.get_masterTableView());
            }
            else {
                alert("No changes to save");
            }
            return false;
        }

        function ibCancelChanges_OnClientClick(sender) {
            var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
            var rgAltKeyChanges = rgAltKeys.get_batchEditingManager().hasChanges(rgAltKeys.get_masterTableView());

            if (rgAltKeyChanges == true) {
                if (confirm("There are unsaved changes. Are you sure want to continue?")) {
                    rgAltKeys.get_batchEditingManager().cancelChanges(rgAltKeys.get_masterTableView());
                }
                else {
                    return false;
                }
            }
            else {
                rgAltKeys.get_batchEditingManager().cancelChanges(rgAltKeys.get_masterTableView());
            }
            return false;
        }

    </script>
</telerik:RadScriptBlock>
<div id="divAltKeys" runat="server">
    <table id="tblAltKy" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <asp:HiddenField ID="hfObjectType" runat="server" />
                <asp:HiddenField ID="hfAltKeyContextID" runat="server" />
                <asp:HiddenField ID="hfAltKeyContextValue" runat="server" />
                <asp:HiddenField ID="hfAltKeyInitEdit" runat="server" />
                <asp:HiddenField ID="hfAltKeyValue" runat="server" />
                <asp:HiddenField ID="hfAltEffDate" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgAltKeys" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowSorting="true" AllowAutomaticUpdates="True" DataSourceID="edsObjClsInstance"
                    Width="100%" AutoGenerateColumns="False" AllowFilteringByColumn="false" GroupPanelPosition="Top">
                    <ClientSettings>
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="100px" />
                        <Selecting AllowRowSelect="true" />
                        <ClientEvents OnGridCreated="rgAltKeys_OnGridCreated" OnCommand="rgAltKeys_OnCommand"
                            OnBatchEditOpened="rgAltKeys_OnBatchEditOpened" OnBatchEditClosed="rgAltKeys_OnBatchEditClosed" />
                    </ClientSettings>
                    <ValidationSettings ValidationGroup="vgAltKeys" />
                    <MasterTableView EditMode="Batch" DataKeyNames="OBJ_INS_ID" DataSourceID="edsObjClsInstance"
                        BatchEditingSettings-EditType="Row" BatchEditingSettings-OpenEditingEvent="Click"
                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                        <RowIndicatorColumn Visible="False">
                        </RowIndicatorColumn>
                        <ExpandCollapseColumn Created="True">
                        </ExpandCollapseColumn>
                        <CommandItemSettings AddNewRecordText="Add Alt Key" />
                        <CommandItemTemplate>
                            <table width="100%">
                                <tr>
                                    <td style="width: 100px">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            Style="vertical-align: top;" OnClientClick=" return lnkAddRcd_OnClientClick(this);"
                                            CommandName="InitInsert" />
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return lnkAddRcd_OnClientClick(this);"
                                            Style="vertical-align: top;" CommandName="InitInsert" Text="Add Alt Key" SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td style="width: 100px">
                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                            Style="vertical-align: top;" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"
                                            Style="vertical-align: top;"></asp:LinkButton>
                                    </td>
                                    <td>
                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                            OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Style="vertical-align: top;"
                                            Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px">
                                        <asp:LinkButton ID="lnkAltKeyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 63px; white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAltKeyFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME column"
                                FilterControlWidth="80%" DataType="System.String" UniqueName="OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME"
                                DataField="OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME" HeaderText="Alt Key"
                                SortExpression="OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true" AllowSorting="true">
                                <EditItemTemplate>
                                    <asp:Label ID="lblEditName" runat="server" SkinID="NoBold" Text='<%# Eval("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblName" runat="server" SkinID="NoBold" Text='<%# Eval("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME") %>'></asp:Label>
                                </ItemTemplate>
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbName" runat="server" AutoPostBack="false" TabIndex="301"
                                        DataSourceID="sdsObjClassification" DataTextField="NAME" DataValueField="OBJ_CLS_ID"
                                        MarkFirstMatch="True" HighlightTemplatedItems="True" DropDownWidth="350px" Width="80%"
                                        EmptyMessage="Select" Filter="StartsWith" OnClientSelectedIndexChanged="rcbName_OnClientSelectedIndexChanged"
                                        OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 400px;">
                                                        <asp:Label ID="lblName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvAltKeys" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAltKeys" runat="server" Display="Dynamic" ControlToValidate="rcbName"
                                        ErrorMessage="Please select Alt Key" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter OBJECT_CLASS_VALUES.OBJ_CLS_VALUE column"
                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                SortExpression="OBJECT_CLASS_VALUES.OBJ_CLS_VALUE" DataType="System.String" UniqueName="OBJECT_CLASS_VALUES.OBJ_CLS_VALUE"
                                HeaderText="Value" DataField="OBJECT_CLASS_VALUES.OBJ_CLS_VALUE" AllowSorting="true">
                                <EditItemTemplate>
                                    <asp:Label ID="lblClsValue" runat="server" SkinID="NoBold" Text='<%# Eval("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblValue" runat="server" SkinID="NoBold" Text='<%# Eval("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE") %>'></asp:Label>
                                </ItemTemplate>
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbValue" runat="server" AppendDataBoundItems="false" TabIndex="302"
                                        DropDownWidth="200px" OnClientItemsRequested="rcbValue_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbValue_OnClientSelectedIndexChanged" OnClientDropDownOpened="rcbValue_OnClientDropDownOpened"
                                        OnClientItemsRequesting="rcbValue_OnClientItemsRequesting" Width="70%" MarkFirstMatch="true"
                                        EmptyMessage="" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetAltKeysValue">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvValue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAltValue" runat="server" ControlToValidate="rcbValue"
                                        ErrorMessage="Please select Value" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                FilterControlWidth="70%" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadDatePicker ID="rdpAltKyEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="303">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpAltKyEffDate"
                                        ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                FilterControlWidth="70%" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadDatePicker ID="rdpAltKyTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        runat="server" Culture="en-US" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                        Width="100px">
                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="304">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                                FilterControlWidth="90%" HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbNotes" Style="text-transform: uppercase" runat="server"
                                        TabIndex="305" LabelWidth="64px" MaxLength="80" Resize="None" Text='<%# Bind("NOTES") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%">
                                    </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblNotes" runat="server" SkinID="NoBold" Text='<%# Eval("NOTES") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME"
                                ConfirmTextFormatString="Are you sure you want to delete this Alt Key - {0}?"
                                FilterControlAltText="Filter column column" UniqueName="AltKeyDeletecolumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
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
</div>
<asp:EntityDataSource ID="edsObjClsInstance" runat="server" DefaultContainerName="ucAltKeysEntities"
    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
    EntitySetName="OBJECT_CLASS_INSTANCES" OrderBy="it.[effective_date] DESC, it.[termination_date] DESC"
    Include="OBJECT_CLASS_VALUES, OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS">
    <InsertParameters>
        <asp:Parameter Name="OBJ_VAL_ID" DbType="Int32" />
    </InsertParameters>
</asp:EntityDataSource>
<asp:SqlDataSource ID="sdsObjClassification" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	obj_cls_id
  , name
FROM
	object_classifications	oc
	JOIN object_types		ot	ON ( oc.obj_typ_id = ot.obj_typ_id )
WHERE
	ot.obj_typ_code = :P_OBJ_TYP_CODE
ORDER BY
        oc.NAME">
    <SelectParameters>
        <asp:ControlParameter ControlID="hfObjectType" PropertyName="Value" DbType="String"
            Name="P_OBJ_TYP_CODE" />
    </SelectParameters>
</asp:SqlDataSource>
