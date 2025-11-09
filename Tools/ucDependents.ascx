<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDependents.ascx.vb"
    Inherits="Tools_ucDependents" %>
<telerik:RadScriptBlock ID="rsbDependents" runat="server">
    <script language="javascript" type="text/javascript">
        var editedIndex;
        var getdepflag = "Y";
        var rowssn;
        var FID_SSN;

        function rgDependents_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 0 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.67) + "px";
            }
            if ($find("<%= rgDependents.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgDependents.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

        function rgDependents_OnCommand(sender, args) {
            editedIndex = args.get_commandArgument();
            var rtbDepID;

            if (document.getElementById("<%= hfDepPtyid.ClientID %>").value == 0) {
                alert("Please select a Party or save if this is a new Party");
                args.set_cancel(true);
            }

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("valDependents")) {
                    args.set_cancel(true);
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
                else {
                    var rgDependents = $find("<%=rgDependents.clientID%>").get_masterTableView();
                    if (getdepflag == "Y") {
                        var DepSSN = $find(args.get_tableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbInstFidSSN")).get_value();
                        var relCode = $find(args.get_tableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbRelationship")).get_text();
                        rtbDepID = $find(args.get_tableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbDepID"));
                        var EmpSSN = document.getElementById("<%= hfEmpSSN.ClientID %>").value

                        if (DepSSN == EmpSSN) {
                            args.set_cancel(true);
                            wsGroups.getDependantSSN(document.getElementById("<%= hfDepPtyid.ClientID %>").value, relCode, getsuccess, getfailure);
                        }
                        else {
                            args.set_cancel(true);
                            wsGroups.validate_dep_pty_ssn(DepSSN, getchksucess, getchkfailure);
                        }
                    }
                }

            }


            function getchkfailure(result) {
                alert(result);
            }

            function getsuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    rtbDepID.set_value(result.split("|")[1]);
                    getdepflag = "N";
                    var masterTable = $find("<%= rgDependents.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("PerformInsert", '');
                    getdepflag = "Y";
                }
            }

            function getfailure(result) {
                alert(result);
            }

            function getchksucess(result) {
                if (result == "SUCCESS") {
                    if (DepSSN == EmpSSN) {
                        wsGroups.getDependantSSN(document.getElementById("<%= hfDepPtyid.ClientID %>").value, relCode, getsuccess, getfailure);
                    }
                    else {
                        getdepflag = "N";
                        var masterTable = $find("<%= rgDependents.ClientID %>").get_masterTableView();
                        masterTable.fireCommand("PerformInsert", '');
                        getdepflag = "Y";
                    }

                }
                else {
                    alert(result);
                }
            }



            function getEditsuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    rtbDepID.set_value(result.split("|")[1]);
                    getdepflag = "N";
                    var masterTable = $find("<%= rgDependents.ClientID %>").get_masterTableView();
                    masterTable.fireCommand("Update", editedIndex);
                    getdepflag = "Y";
                }
            }

            function geteditchksucess(result) {
                if (result == "SUCCESS") {
                    if (DepSSN == EmpSSN) {
                        wsGroups.getDependantSSN(document.getElementById("<%= hfDepPtyid.ClientID %>").value, relCode, getsuccess, getfailure);
                    }
                    else {
                        getdepflag = "N";
                        var masterTable = $find("<%= rgDependents.ClientID %>").get_masterTableView();
                        masterTable.fireCommand("Update", editedIndex);
                        getdepflag = "Y";
                    }

                }
                else {
                    alert(result);
                }
            }

            if (args.get_commandName() == "Update") {
                var FID_SSN = $find(sender.get_id()).get_masterTableView().get_editItems()[0].getDataKeyValue("FID_SSN");
                if (getdepflag == "Y") {
                    var DepEditSSN = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rtbFIDSSN")).get_value();
                    var EmpSSN = document.getElementById("<%= hfEmpSSN.ClientID %>").value
                    var relCode = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbRelationship")).get_text();
                    rtbDepID = $find(args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rtbDepID"));

                    if ((DepEditSSN != FID_SSN) && (DepEditSSN == EmpSSN)) {
                        args.set_cancel(true);
                        wsGroups.getDependantSSN(document.getElementById("<%= hfDepPtyid.ClientID %>").value, relCode, getEditsuccess, getfailure);
                    }
                    else if ((DepEditSSN != FID_SSN) && (DepEditSSN != EmpSSN)) {
                        args.set_cancel(true);
                        wsGroups.validate_dep_pty_ssn(DepEditSSN, geteditchksucess, getchkfailure);
                    }
                }
            }

        }

        function rcbComboBox_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function imgAddRecordDep_OnClientClick(sender) {
            if (document.getElementById("<%= hfDepPtyid.ClientId %>").value == "") {
                alert("Please select a Party or save if this is a new Party");
                return false;
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tb1Dependent" runat="server" width="100%">
    <tr>
        <td>
            <asp:HiddenField ID="hfDepPtyid" runat="server" />
            <asp:HiddenField ID="hfEmpSSN" runat="server" />
            <asp:HiddenField ID="hfEmpLstName" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <table width="100%" style="table-layout: fixed" id="tb1Dependents" runat="server">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgDependents" runat="server" DataSourceID="edsDependent" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                            AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AutoGenerateColumns="false">
                            <ValidationSettings ValidationGroup="valDependents" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgDependents_GridCreated" OnCommand="rgDependents_OnCommand" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" DataKeyNames="PTY_ID" DataSourceID="edsDependent"
                                AllowMultiColumnSorting="True" EditMode="InPlace" ClientDataKeyNames="FID_SSN ,PTY_ID">
                                <CommandItemSettings AddNewRecordText="Add Dependent" />
                                <CommandItemTemplate>
                                    <table id="tblDepCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Dependent" OnClientClick=" return imgAddRecordDep_OnClientClick(this);"
                                                    CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecordDep_OnClientClick(this);"
                                                    CommandName="InitInsert" Text="Add Dependent" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkDepClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkDepLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="DepenEdit">
                                        <HeaderStyle Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn HeaderText="" UniqueName="DepNotes" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgDepNotes" runat="server" Height="18px" Width="18px" ToolTip="Notes"
                                                Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'
                                                ImageUrl="~/Picture/Notes.png" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="" UniqueName="DepAttach" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgDepAttach" runat="server" Height="18px" Width="18px" ToolTip="Attachments"
                                                Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'
                                                ImageUrl="~/Picture/paper_clip.png" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="" UniqueName="DepCobra" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgCobra" runat="server" ToolTip="COBRA" ImageUrl="~/Picture/COBRA.png"
                                                Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'
                                                Height="25px" Width="25px" OnClientClick="return btnCOBRA_OnClientClicked(this ,'DEPENDANT')" />
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Relationship" DataType="System.String" DataField="REL_CODE"
                                        UniqueName="REL_CODE" AllowFiltering="false">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbRelationship" runat="server" EmptyMessage="Select" Width="120px"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith" TabIndex="21"
                                                MarkFirstMatch="true" DataSourceID="sdsRelat" DataValueField="REL_TYP_ID" DataTextField="REL_CODE">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRelaCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvRelaCde" runat="server" ControlToValidate="rcbRelationship"
                                                ErrorMessage="Please select Relationship" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRelaship" runat="server" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" Wrap="true" />
                                        <ItemStyle Width="180px" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                        HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbFIDSSN" runat="server" Text='<%# Bind("FID_SSN") %>' MaxLength="12"
                                                Width="100px" TabIndex="22" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblFidSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFidSSN" runat="server" ControlToValidate="rtbFIDSSN"
                                                ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbInstFidSSN" runat="server" Text='<%# Bind("FID_SSN") %>'
                                                MaxLength="12" Width="100px" TabIndex="22">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblInstFidSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFidSSN" runat="server" ControlToValidate="rtbInstFidSSN"
                                                ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%#Eval("FID_SSN")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                        <ItemStyle Width="150px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DEP_ID" FilterControlAltText="Filter DEP_ID column"
                                        HeaderText="ID" SortExpression="DEP_ID" UniqueName="DEP_ID" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="30%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbDepID" runat="server" Text='<%# Bind("DEP_ID") %>' MaxLength="2"
                                                Width="30px" Style="text-transform: uppercase" TabIndex="23" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDepID" runat="server" SkinID="NoBold" Text='<%#Eval("DEP_ID")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                        HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Text='<%# Bind("FIRST_NAME") %>'
                                                MaxLength="40" Style="text-transform: uppercase" TabIndex="24" Width="150px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblFirNme" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvFirNme" runat="server" ControlToValidate="rtbFirstName"
                                                ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%#Eval("FIRST_NAME")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                                        HeaderText="MI" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL" AutoPostBackOnFilter="true"
                                        FilterControlWidth="30%" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMidInitial" runat="server" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                MaxLength="10" Style="text-transform: uppercase" TabIndex="25" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMiddIni" runat="server" SkinID="NoBold" Text='<%#Eval("MIDDLE_INITIAL")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                        <ItemStyle Width="60px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                        HeaderText="Last Name" SortExpression="NAME" UniqueName="NAME" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbLstNme" runat="server" Text='<%# Bind("NAME") %>' MaxLength="40"
                                                Style="text-transform: uppercase" TabIndex="26" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblNme" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvLstNme" runat="server" ControlToValidate="rtbLstNme"
                                                ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbInstLstNme" runat="server" Text='<%# Bind("NAME") %>'
                                                MaxLength="40" Style="text-transform: uppercase" TabIndex="26" Width="150px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblNme" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvLstNme" runat="server" ControlToValidate="rtbInstLstNme"
                                                ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLstNme" runat="server" SkinID="NoBold" Text='<%#Eval("NAME")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="SUFFIX" FilterControlAltText="Filter SUFFIX column"
                                        HeaderText="Suffix" SortExpression="SUFFIX" UniqueName="SUFFIX" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="30%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50px" EmptyMessage="Select"
                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" MarkFirstMatch="true"
                                                TabIndex="27" AppendDataBoundItems="true" EnableLoadOnDemand="true" SelectedValue='<%# Bind("SUFFIX") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSuffix" runat="server" SkinID="NoBold" Text='<%#Eval("SUFFIX")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle Width="80px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DEPENDENT_SSN" FilterControlAltText="Filter DEPENDENT_SSN column"
                                        HeaderText="Dep SSN" SortExpression="DEPENDENT_SSN" UniqueName="DEPENDENT_SSN"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbDepSSN" runat="server" Text='<%# Bind("DEPENDENT_SSN") %>'
                                                MaxLength="12" Width="120px" TabIndex="28" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDepSSN" runat="server" SkinID="NoBold" Text='<%#Eval("DEPENDENT_SSN")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                                        HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbGender" runat="server" Width="90px" TabIndex="29" SelectedValue='<%# Bind("GENDER") %>'
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Male" Value="M" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblGdr" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvGender" runat="server" ControlToValidate="rcbGender"
                                                ErrorMessage="Please select Gender" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblGender" runat="server" SkinID="NoBold" Text='<%# IIF(Eval("GENDER")="M","Male","Female") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                        <ItemStyle Width="150px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="BIRTH_DATE" FilterControlAltText="Filter BIRTH_DATE column"
                                        HeaderText="DOB" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" AutoPostBack="false"
                                                DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("BIRTH_DATE") %>'
                                                MinDate="01-01-1900" DateInput-TabIndex="30">
                                                <DateInput ID="dirdpDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblDtBirth" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvDtBrh" runat="server" ControlToValidate="rdpDOB"
                                                ErrorMessage="Please choose Date of Birth" ForeColor="Red" ValidationGroup="valDependents"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDOB" runat="server" SkinID="NoBold" Text='<%#Eval("BIRTH_DATE","{0:MM-dd-yyyy}")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="180px" />
                                        <ItemStyle HorizontalAlign="Center" Width="180px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DATE_OF_DEATH" DataType="System.DateTime"
                                        FilterControlAltText="Filter DATE_OF_DEATH column" HeaderText="Date of Death"
                                        FilterControlWidth="50%" SortExpression="DATE_OF_DEATH" UniqueName="DATE_OF_DEATH"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpDOD" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("DATE_OF_DEATH") %>'>
                                                <DateInput ID="dirdpDOD" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="31">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDtDeath" runat="server" SkinID="NoBold" Text='<%#Eval("DATE_OF_DEATH")%>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle Width="100px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DepDeleteColumn"
                                        ConfirmText="Are you sure want to delete the Dependent?">
                                        <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<asp:SqlDataSource ID="sdsRelat" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT rel_typ_id,rel_code FROM relationship_types"></asp:SqlDataSource>
<asp:EntityDataSource ID="edsDependent" runat="server" ConnectionString="name=EnrollPartyEntities"
    DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
    Include="PARTY_RELATIONSHIPS" EnableInsert="True" EnableUpdate="True" EntitySetName="PARTIES"
    OrderBy="it.BIRTH_DATE">
    <%--  <WhereParameters>
        <asp:ControlParameter ControlID="hfDepPtyid" DbType="Int32" PropertyName="Value"
            DefaultValue="0" Name="P_PTY_ID" />
    </WhereParameters>--%>
</asp:EntityDataSource>
