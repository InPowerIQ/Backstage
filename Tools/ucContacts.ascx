<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucContacts.ascx.vb" Inherits="Tools_ucContacts" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="uc1" %>
<style type="text/css">
    div.RadGrid .rgSelectedRow
    {
        background-color: rgb(151, 184, 232) !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbContact" runat="server">
    <script type="text/javascript">
        var rdpConEffDate;
        var ScrolPos;
        var ConRowIndex;
        var AllowRowSelect = "Y";

        function rgContacts_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                ConRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgContacts_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (($find("<%= rgContactsInfo.ClientID %>").get_editItems().length > 0) || ($find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                    alert("Please save or cancel the Contact Info Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[ConRowIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgContactsInfo_OnCommand(sender, args) {

            if ((args.get_commandName() == "InitInsert") || (args.get_commandName() == "Edit")) {
                if (($find("<%= rgContacts.ClientID %>").get_editItems().length > 0) || ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                    alert("Please save or cancel the Contact Changes");
                    args.set_cancel(true);
                }
                else if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please add Contact before adding Contact Info");
                    args.set_cancel(true);
                }
                else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Reporting Location Changes");
                    args.set_cancel(true);
                }
                else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Plan Changes");
                    args.set_cancel(true);
                }
            }
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgContactsInfo")) {
                    args.set_cancel(true);
                }
            }
        }

        function rgContacts_OnCommand(sender, args) {
            var rgContactsInfo = $find("<%=rgContactsInfo.ClientID %>");
            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgContacts")) {
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%=hfContactPtyID.ClientID %>").value == "") {
                    alert("Please select SSN");
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgContacts")) {
                    args.set_cancel(true);
                }
            }
            else if (args.get_commandName() == "CancelUpdate") {
                Page_BlockSubmit = false;
            }
            else if (args.get_commandName() == "Edit") {
                if ((document.getElementById("<%= hfContactId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Reporting Location Changes");
                    args.set_cancel(true);
                }
                else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                    alert("Please save or cancel the Plan Changes");
                    args.set_cancel(true);
                }
                else if (($find("<%= rgContactsInfo.ClientID %>").get_editItems().length > 0) || ($find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                    alert("Please save or cancel the Contact Info Changes");
                    args.set_cancel(true);
                }
            }
        }

        function rcbConMethod_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbConMethod = sender.get_id();
            var senderID = sender.get_element().id;

            var lblItemInfo = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbConMethod", "lblEditConInfo")).innerHTML = lblItemInfo;
            var lblItemEffDate = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
            document.getElementById(senderID.replace("rcbConMethod", "lblEditConInfEffDate")).innerHTML = lblItemEffDate;
            var lblItemTerDate = eventArgs.get_item().get_element().getElementsByTagName("span")[3].innerHTML;
            document.getElementById(senderID.replace("rcbConMethod", "lblEditConInfTermDate")).innerHTML = lblItemTerDate;
            var lblItemQualifier = eventArgs.get_item().get_element().getElementsByTagName("span")[4].innerHTML;
            document.getElementById(senderID.replace("rcbConMethod", "lblEditConInfQualifier")).innerHTML = lblItemQualifier;
            var lblItemNotes = eventArgs.get_item().get_element().getElementsByTagName("span")[5].innerHTML;
            document.getElementById(senderID.replace("rcbConMethod", "lblEditConInfNotes")).innerHTML = lblItemNotes;
        }


        function imgbtnFindParty_OnClientClick(sender) {
            lblInsertSSNName = document.getElementById(sender.id.replace("imgbtnFindParty", "lblInsertSSNName"));
            rtbEditSSN = $find(sender.id.replace("imgbtnFindParty", "rtbEditSSN"));
            ucPartySearch();
            return false;
        }

        function ucPartySearchReturn(selPtyID) {
            document.getElementById("<%=hfContactPtyID.ClientID %>").value = selPtyID;
            wsBackStage.GetPartyInfo(selPtyID, GetPartyInfoSuccess, GetParytFailure);
        }


        function GetPartyInfoSuccess(partyInfo) {
            rtbEditSSN.set_value(partyInfo.split("|")[0]);
            lblInsertSSNName.innerHTML = partyInfo.split("|")[3] + ", " + partyInfo.split("|")[1] + " " + partyInfo.split("|")[2];
        }

        function GetParytFailure(result) {
            alert(result);
        }


        function rgContacts_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (50 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.5) + "px";
            }
            if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgContactsInfo_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (50 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.5) + "px";
            }
            if ($find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function imgAddRecordCon_OnClientClick(sender) {
            if ((document.getElementById("<%= hfContactId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Reporting Location Changes");
                return false;
            }
            else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please save or cancel the Plan Changes");
                return false;
            }
            else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "REP_LOC_ID") && (document.getElementById("<%= hfContactIdValue.ClientID %>").value == "") || (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please select a Location or save if this is a new Location");
                return false;
            }
            else if ((document.getElementById("<%= hfContactId.ClientID %>").value == "PLN_ID") && (document.getElementById("<%= hfContactIdValue.ClientID %>").value == "") || (document.getElementById("<%= hfContactInitEdit.ClientId  %>").value == "Yes")) {
                alert("Please select a Plan or save if this is a new Plan");
                return false;
            }
            else if (($find("<%= rgContactsInfo.ClientID %>").get_editItems().length > 0) || ($find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_insertItem() != null)) {
                alert("Please save or cancel the Contact Info Changes");
                return false;
            }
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

        function rcbContactTypes_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbConMethod_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }      
    </script>
</telerik:RadScriptBlock>
<table id="tblContacts" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <asp:HiddenField ID="hfContactId" runat="server" />
            <asp:HiddenField ID="hfContactIdValue" runat="server" />
            <asp:HiddenField ID="hfContactPtyID" runat="server" />
            <asp:HiddenField ID="hfContactInitEdit" runat="server" />
            <asp:HiddenField ID="hfContactInfo" runat="server" />
            <asp:HiddenField ID="hfContactChanges" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgContacts" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True" AllowSorting="True" AutoGenerateColumns="False"
                DataSourceID="edsContacts" Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                ResolvedRenderMode="Classic">
                <ValidationSettings ValidationGroup="vgContacts" />
                <ClientSettings EnablePostBackOnRowClick="true" ClientEvents-OnCommand="rgContacts_OnCommand">
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" ScrollHeight="150px" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgContacts_GridCreated" OnRowClick="rgContacts_OnRowClick"
                        OnRowSelecting="rgContacts_OnRowSelecting" />
                </ClientSettings>
                <MasterTableView EditMode="InPlace" DataKeyNames="CON_ID,CONTACT_PTY_ID" DataSourceID="edsContacts"
                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                    <CommandItemSettings AddNewRecordText="Add Contact" />
                    <CommandItemTemplate>
                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Contact" OnClientClick=" return imgAddRecordCon_OnClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkAddBtn" CommandName="InitInsert" OnClientClick="return imgAddRecordCon_OnClientClick(this);"
                                        runat="server" Text="Add Contact" SkinID="NoBold"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkContClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px;">
                                    <asp:LinkButton ID="lnkContactLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ContactEdit"
                            InsertText="Save" UpdateText="Update">
                            <HeaderStyle Width="10px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" Width="10px" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_TYPES.CON_TYP_CODE" UniqueName="CONTACT_TYPES.CON_TYP_CODE"
                            HeaderText="Type" FilterControlAltText="Filter CONTACT_TYPES.CON_TYP_CODE column"
                            SortExpression="CONTACT_TYPES.CON_TYP_CODE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblContactType" runat="server" Text='<%#Eval("CONTACT_TYPES.CON_TYP_CODE")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConType" runat="server" SkinID="NoBold" Text='<%#Eval("CONTACT_TYPES.CON_TYP_CODE")%>'>
                                </asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbContactTypes" runat="server" DataSourceID="edsContactTypes"
                                    EmptyMessage="Select" OnClientKeyPressing="rcbContactTypes_OnClientKeyPressing"
                                    DataValueField="con_typ_id" MarkFirstMatch="true" DataTextField="con_typ_code"
                                    AppendDataBoundItems="true" Filter="StartsWith" Width="75%" SelectedValue='<%# Bind("CON_TYP_ID") %>'
                                    TabIndex="1">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManConType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvConType" runat="server" ControlToValidate="rcbContactTypes"
                                    InitialValue="Select" ErrorMessage="Please select Contact Type" ForeColor="Red"
                                    ValidationGroup="vgContacts" Display="Dynamic"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <HeaderStyle Width="30px" HorizontalAlign="Center" Font-Bold="true" />
                            <ItemStyle Width="30px" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.FID_SSN" SortExpression="PARTIES.FID_SSN"
                            UniqueName="CONTACT_PTY_ID" HeaderText="SSN" FilterControlAltText="Filter PARTIES.FID_SSN column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                            <ItemTemplate>
                                <asp:Label ID="lblSSN" runat="server" Text='<%#Eval("PARTIES.FID_SSN")%>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditfidssn" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.FID_SSN")%>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" style="border: 0px;">
                                            <asp:ImageButton ID="imgbtnFindParty" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                Width="20px" Height="20px" OnClientClick="return imgbtnFindParty_OnClientClick(this)"
                                                TabIndex="2" />
                                        </td>
                                        <td valign="top" style="border: 0px;">
                                            <telerik:RadTextBox ID="rtbEditSSN" runat="server" SkinID="NoBold" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" MaxLength="12">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblErrSSn" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvSSn" runat="server" ControlToValidate="rtbEditSSN"
                                                ErrorMessage="Please select SSN" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                            <uc1:ucPartySearch ID="ucPartySearch" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </InsertItemTemplate>
                            <HeaderStyle Width="40px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                            <ItemStyle Width="40px" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PARTIES.NAME" SortExpression="PARTIES.NAME"
                            UniqueName="ContactPtyName" HeaderText="Name" FilterControlAltText="Filter PARTIES.NAME column"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="90%">
                            <ItemTemplate>
                                <asp:Label ID="lblSSNName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.NAME")%>'></asp:Label>
                                <asp:Label ID="lblNameSep" runat="server" SkinID="NoBold" Text=", "></asp:Label>
                                <asp:Label ID="lblSSNFirstName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.FIRST_NAME")%>'></asp:Label>
                                <asp:Label ID="lblSSnMidIni" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.MIDDLE_INITIAL")%>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditSSNName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.NAME")%>'
                                    TabIndex="3"></asp:Label>
                                <asp:Label ID="lblEditNameSep" runat="server" SkinID="NoBold" Text=", " TabIndex="3"></asp:Label>
                                <asp:Label ID="lblEditSSNFirstName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.FIRST_NAME")%>'
                                    TabIndex="3"></asp:Label>
                                <asp:Label ID="lblEditSSnMidIni" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.MIDDLE_INITIAL")%>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsertSSNName" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Width="60px" HorizontalAlign="Center" Font-Bold="true" />
                            <ItemStyle Width="100px" VerticalAlign="Top" Wrap="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderStyle-Wrap="false"
                            UniqueName="EFFECTIVE_DATE" DataField="EFFECTIVE_DATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <ItemTemplate>
                                <asp:Label ID="lblConEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpConEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput runat="server" TabIndex="4">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManConEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvConEffDate" runat="server" ControlToValidate="rdpConEffDate"
                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgContacts"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" Width="23px" Font-Bold="true" />
                            <ItemStyle Width="23px" VerticalAlign="Top" HorizontalAlign="Center" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Term Date" SortExpression="TERMINATION_DATE"
                            FilterControlAltText="Filter TERMINATION_DATE column" DataField="TERMINATION_DATE"
                            UniqueName="TERMINATION_DATE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            FilterControlWidth="75%">
                            <ItemTemplate>
                                <asp:Label ID="lblConTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpConTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                    DateInput-DateFormat="MM-dd-yyyy">
                                    <DateInput runat="server" TabIndex="5">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpConEffDate"
                                    ErrorMessage="Term date must be greater than effective date" Display="Dynamic"
                                    Operator="GreaterThanEqual" ControlToValidate="rdpConTermDate" ForeColor="Red"
                                    ValidationGroup="vgContacts" Type="Date"></asp:CompareValidator>
                            </EditItemTemplate>
                            <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="25px" />
                            <ItemStyle Width="25px" VerticalAlign="Top" HorizontalAlign="Center" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn HeaderText="Portal Flag?" SortExpression="SHOW_IN_PORTAL_FLAG"
                            FilterControlAltText="Filter SHOW_IN_PORTAL_FLAG column" DataField="SHOW_IN_PORTAL_FLAG"
                            UniqueName="SHOW_IN_PORTAL_FLAG" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                            FilterControlWidth="70%">
                            <ItemTemplate>
                                <asp:CheckBox ID="chPortalFlag" runat="server" Checked='<%# IIF(Eval("SHOW_IN_PORTAL_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chPortalFlag" runat="server" Checked='<%# IIF(Eval("SHOW_IN_PORTAL_FLAG")="Y","True","False") %>'
                                    TabIndex="6" />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chPortalFlag" runat="server" TabIndex="6" />
                            </InsertItemTemplate>
                            <HeaderStyle Width="20px" HorizontalAlign="Center" Font-Bold="true" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="DeleteContact" ConfirmTextFormatString="Are you sure want to delete this Contact - {0}?"
                            ConfirmTextFields="CONTACT_TYPES.CON_TYP_CODE">
                            <HeaderStyle Width="10px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="true" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Label ID="lblContactContact" runat="server" Text="Contact Info: "></asp:Label>
            <telerik:RadGrid ID="rgContactsInfo" runat="server" AllowPaging="True" AllowSorting="True"
                AllowFilteringByColumn="false" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                AllowAutomaticDeletes="true" Width="100%" AutoGenerateColumns="False" CellSpacing="0"
                DataSourceID="edsContactContact" GridLines="None">
                <ValidationSettings ValidationGroup="vgContactsInfo" />
                <ClientSettings ClientEvents-OnCommand="rgContactsInfo_OnCommand">
                    <Selecting AllowRowSelect="true" />
                    <Scrolling UseStaticHeaders="true" ScrollHeight="150px" AllowScroll="true" />
                    <ClientEvents OnGridCreated="rgContactsInfo_GridCreated" />
                </ClientSettings>
                <MasterTableView EditMode="InPlace" DataKeyNames="CON_CON_ID" DataSourceID="edsContactContact"
                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                    <CommandItemSettings AddNewRecordText="Add Contact Info" RefreshText="" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ContactInfoEdit"
                            InsertText="Save" UpdateText="Update">
                            <HeaderStyle Width="10px" Wrap="false" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Center" Width="10px" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE"
                            SortExpression="CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE" UniqueName="CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Contact Method"
                            FilterControlAltText="Filter CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE column"
                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                            HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top"
                            FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfTypCode" runat="server" Text='<%#Eval("CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbConMethod" runat="server" DataValueField="con_inf_id"
                                    AutoPostBack="false" HighlightTemplatedItems="true" DropDownWidth="800px" Width="130px"
                                    Filter="StartsWith" DataTextField="INF_TYP_CODE" EmptyMessage="Select" DataSourceID="sdsContactInfo"
                                    OnClientKeyPressing="rcbConMethod_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbConMethod_OnClientSelectedIndexChanged"
                                    MarkFirstMatch="true" SelectedValue='<%# Bind("CON_INF_ID")%>' TabIndex="1">
                                    <HeaderTemplate>
                                        <table width="800px" runat="server">
                                            <tr>
                                                <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                    <asp:Label ID="lblhdrCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="center" style="width: 150px; max-width: 150px; min-width: 150px;">
                                                    <asp:Label ID="lblhdrInfo" runat="server" Text="Info">
                                                    </asp:Label>
                                                </td>
                                                <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                    <asp:Label ID="lblhdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                </td>
                                                <td style="width: 100px; max-width: 100px; min-width: 100px;" align="center">
                                                    <asp:Label ID="lblhdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                </td>
                                                <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                    <asp:Label ID="lblQualifier" runat="server" Text="Qualifier"></asp:Label>
                                                </td>
                                                <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                    <asp:Label ID="lblNotes" runat="server" Text="Notes"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px; max-width: 100px; min-width: 100px;">
                                                    <asp:Label ID="lblItemCode" runat="server" Text='<%#Eval("INF_TYP_CODE")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                    <asp:Label ID="lblItemInfo" runat="server" Text='<%#Eval("INFO")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                    <asp:Label ID="lblItemEffDate" runat="server" Text='<%#Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                    <asp:Label ID="lblItemTerDate" runat="server" Text='<%#Eval("TERMINATION_DATE","{0:MM-dd-yyyy}")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                    <asp:Label ID="lblItemQualifier" runat="server" Text='<%#Eval("QUALIFIER")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                    <asp:Label ID="lblItemNotes" runat="server" Text='<%#Eval("NOTES")%>' SkinID="NoBold"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManConMethod" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvConMethod" runat="server" ControlToValidate="rcbConMethod"
                                    InitialValue="" ErrorMessage="Please select Contact Method" ForeColor="Red" ValidationGroup="vgContactsInfo"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle Width="35px" HorizontalAlign="Center" Wrap="false" />
                            <ItemStyle Width="35px" HorizontalAlign="Left" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.INFO" SortExpression="CONTACT_INFO.INFO"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter CONTACT_INFO.INFO column"
                            UniqueName="INFO" HeaderText="Info" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ItemStyle-Wrap="false" HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-VerticalAlign="Top" FilterControlWidth="85%">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfo" runat="server" Text='<%#Eval("CONTACT_INFO.INFO")%>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConInfo" runat="server" SkinID="NoBold" TabIndex="2"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle Width="120px" HorizontalAlign="Center" />
                            <ItemStyle Width="120px" HorizontalAlign="Left" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.EFFECTIVE_DATE" SortExpression="CONTACT_INFO.EFFECTIVE_DATE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.DateTime"
                            FilterControlAltText="Filter CONTACT_INFO.EFFECTIVE_DATE column" UniqueName="EFFECTIVE_DATE"
                            HeaderText="Eff Date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ItemStyle-Wrap="false" HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-VerticalAlign="Top">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfEffDate" runat="server" Text='<%#Eval("CONTACT_INFO.EFFECTIVE_DATE","{0:MM-dd-yyyy}")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConInfEffDate" runat="server" SkinID="NoBold" TabIndex="3"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle Width="30px" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Center" Width="30px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.TERMINATION_DATE" SortExpression="CONTACT_INFO.TERMINATION_DATE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.DateTime"
                            FilterControlAltText="Filter CONTACT_INFO.TERMINATION_DATE column" UniqueName="TERMINATION_DATE"
                            HeaderText="Term Date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ItemStyle-Wrap="false" HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-VerticalAlign="Top">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfTermDate" runat="server" Text='<%#Eval("CONTACT_INFO.TERMINATION_DATE","{0:MM-dd-yyyy}")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConInfTermDate" runat="server" SkinID="NoBold" TabIndex="4"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle Width="30px" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Center" Width="30px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.QUALIFIER" SortExpression="CONTACT_INFO.QUALIFIER"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter CONTACT_INFO.QUALIFIER column"
                            UniqueName="QUALIFIER" HeaderText="Qualifier" HeaderStyle-HorizontalAlign="Center"
                            HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" HeaderStyle-Wrap="false"
                            ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top" FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfQualifier" runat="server" Text='<%#Eval("CONTACT_INFO.QUALIFIER")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConInfQualifier" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle Width="50px" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Left" Width="50px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO.NOTES" SortExpression="CONTACT_INFO.NOTES"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter CONTACT_INFO.NOTES column"
                            UniqueName="NOTES" HeaderText="Notes" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            ItemStyle-Wrap="false" HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-VerticalAlign="Top" FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblConInfNotes" runat="server" Text='<%#Eval("CONTACT_INFO.NOTES")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditConInfNotes" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <HeaderStyle Width="50px" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Left" Width="50px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="DeleteContactInfo" ConfirmTextFormatString="Are you sure want to delete this Contact Info- {0}?"
                            ConfirmTextFields="CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE">
                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15px" Wrap="false" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="ContactInfoEdit">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblContactErrMsg" Text="" runat="server" ForeColor="Red"></asp:Label>
            <asp:EntityDataSource ID="edsContactTypes" runat="server" ConnectionString="name=ucContactEntities"
                AutoGenerateOrderByClause="false" DefaultContainerName="ucContactEntities" EnableFlattening="False"
                EntitySetName="CONTACT_TYPES" Select="it.[CON_TYP_ID], it.[CON_TYP_CODE]" OrderBy="it.CON_TYP_CODE">
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsContactInfo" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
                 con_inf_id
                ,inf_typ_code
                ,info
                ,TO_CHAR(effective_date,'DD-MON-YY')  effective_date
                ,TO_CHAR(termination_date,'DD-MON-YY') termination_date
                ,qualifier
                ,notes 
        FROM 
                contact_info ci 
                JOIN contact_info_types  cit ON (cit.inf_typ_id=ci.inf_typ_id)
        WHERE 
                ci.pty_id=:P_PTY_ID
        ORDER BY 
                ci.effective_date desc
               ,ci.termination_date desc">
                <SelectParameters>
                    <asp:ControlParameter ControlID="rgContacts" DbType="Int32" Name="P_PTY_ID" PropertyName="SelectedValues['CONTACT_PTY_ID']"
                        DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:EntityDataSource ID="edsContactContact" runat="server" ConnectionString="name=ucContactEntities"
                DefaultContainerName="ucContactEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="CONTACT_CONTACT_INFO"
                Where="it.CON_ID=@CON_ID" Include="CONTACT_INFO, CONTACT_INFO.CONTACT_INFO_TYPES"
                OrderBy="CASE 
		                                                                            WHEN it.CONTACT_INFO.termination_date IS NULL THEN
			                                                                            1
		                                                                            WHEN it.CONTACT_INFO.termination_date IS NOT NULL THEN
			                                                                            2
	                                                                                END ,it.CONTACT_INFO.termination_date,it.CONTACT_INFO.CONTACT_INFO_TYPES.inf_typ_code,it.CONTACT_INFO.effective_date">
                <InsertParameters>
                    <asp:Parameter DbType="Int32" Name="CON_INF_ID" />
                    <asp:ControlParameter ControlID="rgContacts" DbType="Int32" Name="CON_ID" PropertyName="SelectedValue"
                        DefaultValue="0" />
                </InsertParameters>
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgContacts" DbType="Int32" Name="CON_ID" PropertyName="SelectedValue" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsContacts" runat="server" ConnectionString="name=ucContactEntities"
                DefaultContainerName="ucContactEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="CONTACTS" Include="CONTACT_TYPES,PARTIES"
                OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfContactIdValue" PropertyName="Value" DbType="Int32"
                        Name="REP_LOC_ID" />
                </WhereParameters>
                <InsertParameters>
                    <asp:Parameter DbType="Int32" Name="CONTACT_PTY_ID" />
                    <asp:Parameter DbType="String" Name="SHOW_IN_PORTAL_FLAG" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter DbType="String" Name="SHOW_IN_PORTAL_FLAG" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
