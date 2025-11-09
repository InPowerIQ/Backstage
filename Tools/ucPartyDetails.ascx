<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartyDetails.ascx.vb"
    Inherits="ucPartyDetails" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucExecuteNote.ascx" TagName="ucExecuteNote" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucRxCards.ascx" TagName="ucRxCards" TagPrefix="UC" %>
<telerik:RadAjaxManagerProxy ID="rampParties" runat="server">
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="rdfEnrollment">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblEnrollment" LoadingPanelID="ralpEnrollment" />
                <telerik:AjaxUpdatedControl ControlID="tblPartyDetails" />
                <telerik:AjaxUpdatedControl ControlID="rdfEnrollment" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
    <script type="text/javascript">
        var CurrentDate = new Date().format("MM-dd-yyyy");
        var CheckValidationFlag = 'Y';
        var DependentNote;

        function rbFind_OnClientClicked(sender) {
            ucPartySearch();
            return false;
        }

        function ucPartySearchReturn(selPtyID, StudentFlag, Stu_id, Student_id) {
            document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfAllowSeq").value = ""
            document.getElementById("<%= hfSelPtyID.ClientID %>").value = selPtyID;

            if (StudentFlag == "Y") {
                ucPartyDetailsReturn(selPtyID, StudentFlag, Stu_id, Student_id);

            }
            else {
                ucPartyDetailsReturn(selPtyID, StudentFlag);

            }


            ucDepExecuteNote(selPtyID, "PARTY")
        }

        function ucDepExecuteNote(selPtyID, context) {
            DependentNote = context;
            document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
            document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfPtyID").value = selPtyID;
            document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "PTY_ID";
            ucExecuteNote()
        }

        function ucExecuteNoteReturn() {
            if (DependentNote == "PARTY") {
                document.getElementById("<%=btnRdfEnroll.ClientID %>").click();
            }
        }

        function rcbComboBox_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                    sender.commitChanges();
                }
            }
        }

        function imgAddParty_OnClientClicked(sender) {
            document.getElementById("<%= hfSelPtyID.ClientID %>").value = "0";
            ucPartyDetailsReturn(document.getElementById("<%= hfSelPtyID.ClientID %>").value);
        }

        function imgBtnEditSave_OnClientClick(sender) {
            if (!Page_ClientValidate("vgEnroll")) {
                Page_BlockSubmit = false;
                return false;
            }
            else {
                var EmpSSN = $find(sender.id.replace("imgBtnSave", "rtbSSN")).get_value();

                var DBSSN = document.getElementById(sender.id.replace("imgBtnSave", "hfDBSSN")).value;
                if ((EmpSSN != "") && (EmpSSN != DBSSN)) {
                    if (CheckValidationFlag == "Y") {
                        wsGroups.validate_pty_ssn(EmpSSN, getEditSuccess, getEditFailure);
                        return false;
                    }

                }
            }

            function getEditSuccess(result) {
                if (result == "SUCCESS") {
                    CheckValidationFlag = "N";
                    document.getElementById(sender.id).click();
                    CheckValidationFlag = "Y";
                }
                else {
                    alert(result);
                    return false;
                }
            }

            function getEditFailure(result) {
                alert(result);
                return false;
            }
        }
        function imgBtnCancel_OnClientClick(sender) {
            Page_BlockSubmit = false;
        }

        function imgBtnSave_OnClientClick(sender) {

            if (!Page_ClientValidate("vgEnroll")) {
                Page_BlockSubmit = false;
                return false;
            }
            else {
                var EmpSSN = $find(sender.id.replace("imgBtnSave", "rtbSSN")).get_value();
                if (EmpSSN != "") {

                    if (CheckValidationFlag == "Y") {
                        wsGroups.validate_pty_ssn(EmpSSN, getSuccess, getFailure);
                        return false;
                    }

                }
            }

            function getSuccess(result) {
                if (result == "SUCCESS") {
                    CheckValidationFlag = "N";

                    document.getElementById(sender.id).click();
                    CheckValidationFlag = "Y";
                }
                else {
                    alert(result);
                    return false;
                }
            }

            function getFailure(result) {
                alert(result);
                return false;
            }
        }

        function imageNotes_OnClientClick(sender, args) {
            alert("Please select or save a Party before adding a Note");
            return false;
        }

        function imageAttach_OnClientClick(sender, args) {
            alert("Please select or save a Party before adding a Attachment");
            return false;
        }


        function rbRXCards_OnClientClicked(sender, args) {
            if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                alert("Employee Details Can NotFind..Please save the information first..And then Press this Button");
            }
            else {
                var rtbSSN = $find(sender.get_id().replace("rbtnRXCards", "rtbSSN")).get_value();
                var rtbFirstName = $find(sender.get_id().replace("rbtnRXCards", "rtbFstName")).get_value();
                var rtbLastName = $find(sender.get_id().replace("rbtnRXCards", "rtbLastName")).get_value();
                ucRxCards(document.getElementById("<%= hfSelPtyID.ClientID %>").value, rtbSSN, rtbFirstName, rtbLastName)
            }
        }

        function rbtnRXCards_OnClientClicked(sender, args) {
            alert("Employee Details Can NotFind..Please save the information first..And then Press this Button");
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
<table id="tblPartyDetails" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td valign="top">
            <telerik:RadDataForm ID="rdfEnrollment" runat="server" DataKeyNames="PTY_ID" DataSourceCount="0"
                ResolvedRenderMode="Classic" DataSourceID="edsParty">
                <ItemTemplate>
                </ItemTemplate>
                <EditItemTemplate>
                    <table id="tblEditPty" runat="server" width="100%" cellpadding="0" cellspacing="0">
                        <tr>
                            <td valign="top">
                                <table id="tblEditImg" runat="server">
                                    <tr>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddParty_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 16%">
                                            <table>
                                                <tr>
                                                    <td valign="top" align="right" style="width: 30%">
                                                        <asp:Label ID="lblSSN" runat="server" Width="100%" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" Label="" MaxLength="12" Width="100%"
                                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("FID_SSN") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:HiddenField ID="hfDBSSN" runat="server" Value='<%# Eval("FID_SSN") %>' />
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFidSSN" runat="server" ControlToValidate="rtbSSN"
                                                            ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="vgEnroll" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFidSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 24%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblFirstName" runat="server" Width="100%" Text="First Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbFstName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("FIRST_NAME") %>'
                                                                        MaxLength="40">
                                                                    </telerik:RadTextBox>
                                                                    <%-- <telerik:RadTextBox ID="rtbFstName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        TabIndex="2" Text='<%# Bind("FIRST_NAME") %>' MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>--%>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvFstName" runat="server" ControlToValidate="rtbFstName"
                                                                        ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="vgEnroll"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblFstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 8%; padding-left: 2%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMI" runat="server" Width="100%" Text="MI "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbMI" runat="server" Width="100%" MaxLength="10" Style="text-transform: uppercase"
                                                                        TabIndex="3" Text='<%# Bind("MIDDLE_INITIAL") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 25%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblLastName" runat="server" Width="100%" Text="Last Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        TabIndex="4" Text='<%# Bind("NAME") %>' MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvLstName" runat="server" ControlToValidate="rtbLastName"
                                                                        ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="vgEnroll"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblLstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td align="left" valign="top" style="width: 20%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 5%">
                                                        <asp:Label ID="lblSuffix" Width="100%" runat="server" Text="Suffix "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 10%">
                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50%" SelectedValue='<%# Bind("SUFFIX") %>'
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" TabIndex="5">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgNotes" runat="server" Height="18px" Width="18px" ToolTip="Notes"
                                                Visible="true" ImageUrl="~/Picture/Notes.png" OnClientClick="return imageNotes_OnClientClick(this);" />&nbsp;&nbsp;
                                        </td>
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imgAttachement_OnClientClick(this);" />
                                        </td>
                                        <td valign="top" style="width: 19%">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 18%">
                                                        <asp:Label ID="lblGender" runat="server" Width="100%" Text="Gender "></asp:Label>
                                                        &nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" align="left" style="width: 60%; padding-left: 2%">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="50%" SelectedValue='<%# Bind("GENDER") %>'
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                                            TabIndex="6">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 15%">
                                            <table width="100%" cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td align="right" valign="top" style="width: 20%">
                                                        <asp:Label ID="lblDOB" runat="server" Width="100%" Text="DOB "></asp:Label>&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                                            Width="80%" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>'>
                                                            <DateInput ID="diEditDOB" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="7">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 33%; padding-left: 10%;" valign="top">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 41%">
                                                        <asp:Label ID="lblMaritalStatus" Width="100%" runat="server" Text="Marital Status"></asp:Label>
                                                        &nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" Width="60%" runat="server" AutoPostBack="false"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            TabIndex="8" SelectedValue='<%# Bind("MARITAL_STATUS") %>'>
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 27%">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" colspan="6">
                                            <table width="100%" cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="center" colspan="7" style="width: 100%; padding-top: 0.5%">
                                                        <telerik:RadButton ID="rbSearch" runat="server" Text="Search" AutoPostBack="false"
                                                            OnClientClicked="rbSearch_OnClientClicked" Width="105px">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbtnRXCards" runat="server" Text="RX Cards" AutoPostBack="false"
                                                            Width="105px" OnClientClicked="rbRXCards_OnClientClicked">
                                                        </telerik:RadButton>
                                                        <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="Update" ToolTip="Update"
                                                            TabIndex="9" OnClientClick="return imgBtnEditSave_OnClientClick(this);" ValidationGroup="vgEnroll"
                                                            ImageUrl="~/Picture/Update.gif" />
                                                        <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                            TabIndex="10" OnClientClick="return imgBtnCancel_OnClientClick(this);" ImageUrl="~/Picture/Cancel.gif" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </EditItemTemplate>
                <EmptyDataTemplate>
                    <table id="tblEmpPty" runat="server" width="100%" cellpadding="0" cellspacing="0">
                        <tr>
                            <td valign="top">
                                <table id="tblImg" runat="server">
                                    <tr>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddParty_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 16%">
                                            <table>
                                                <tr>
                                                    <td valign="top" align="right" style="width: 30%">
                                                        <asp:Label ID="lblSSN" runat="server" Width="100%" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" Label="" MaxLength="12" Width="100%"
                                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFidSSN" runat="server" ControlToValidate="rtbSSN"
                                                            ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="vgEnroll" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFidSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 24%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblFirstName" runat="server" Width="100%" Text="First Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbFstName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40" TabIndex="2">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblFstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 8%; padding-left: 2%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMI" runat="server" Width="100%" Text="MI "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbMI" runat="server" Width="100%" MaxLength="10" Style="text-transform: uppercase"
                                                                        TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 25%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblLastName" runat="server" Width="100%" Text="Last Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40" TabIndex="4">
                                                                    </telerik:RadTextBox>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvLstName" runat="server" ControlToValidate="rtbLastName"
                                                                        ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="vgEnroll"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblLstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td align="left" valign="top" style="width: 20%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 5%">
                                                        <asp:Label ID="lblSuffix" Width="100%" runat="server" Text="Suffix "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 10%">
                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50%" MarkFirstMatch="true"
                                                            TabIndex="5" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgNotes" runat="server" Height="18px" Width="18px" ToolTip="Notes"
                                                Visible="true" ImageUrl="~/Picture/Notes.png" OnClientClick="return imageNotes_OnClientClick(this);" />&nbsp;&nbsp;
                                        </td>
                                        <td valign="top" style="width: 3%">
                                            <asp:ImageButton ID="imgAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imageAttach_OnClientClick(this);" />
                                        </td>
                                        <td valign="top" style="width: 19%">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 18%">
                                                        <asp:Label ID="lblGender" runat="server" Width="100%" Text="Gender"></asp:Label>&nbsp;
                                                    </td>
                                                    <td valign="top" align="left" style="width: 60%; padding-left: 2%">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="50%" MarkFirstMatch="true"
                                                            TabIndex="6" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 15%">
                                            <table width="100%" cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td align="right" valign="top" style="width: 20%">
                                                        <asp:Label ID="lblDOB" runat="server" Width="100%" Text="DOB "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                                            Width="80%" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            DateInput-TabIndex="7">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 33%; padding-left: 10%;" valign="top">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 41%">
                                                        <asp:Label ID="lblMaritalStatus" Width="100%" runat="server" Text="Marital Status"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" Width="60%" runat="server" AutoPostBack="false"
                                                            TabIndex="8" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td align="left" style="width: 27%">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" colspan="6">
                                            <table width="100%" cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="center" style="width: 100%">
                                                        <telerik:RadButton ID="rbSearch" runat="server" Text="Search" AutoPostBack="false"
                                                            TabIndex="9" Width="105px" OnClientClicked="rbSearch_OnClientClicked">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbtnRXCards" runat="server" Text="RX Cards" AutoPostBack="false"
                                                            TabIndex="10" Width="105px" OnClientClicked="rbtnRXCards_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </EmptyDataTemplate>
                <InsertItemTemplate>
                    <table id="tblInsPty" runat="server" width="100%" cellpadding="0" cellspacing="0">
                        <tr>
                            <td valign="top">
                                <table id="tblInsImg" runat="server">
                                    <tr>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                CommandName="InitInsert" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddParty_OnClientClicked(this);" />
                                        </td>
                                        <td valign="top" style="width: 16%">
                                            <table>
                                                <tr>
                                                    <td valign="top" align="right" style="width: 30%">
                                                        <asp:Label ID="lblSSN" runat="server" Width="100%" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="12" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="1" Text='<%# Bind("FID_SSN") %>'>
                                                        </telerik:RadTextBox>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvFidSSN" runat="server" ControlToValidate="rtbSSN"
                                                            ErrorMessage="Please enter SSN" ForeColor="Red" ValidationGroup="vgEnroll" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFidSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 24%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblFirstName" runat="server" Width="100%" Text="First Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbFstName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("FIRST_NAME") %>'
                                                                        MaxLength="40">
                                                                    </telerik:RadTextBox>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvFstName" runat="server" ControlToValidate="rtbFstName"
                                                                        ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="vgEnroll"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblFstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 8%; padding-left: 2%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMI" runat="server" Width="100%" Text="MI "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <table width="100%">
                                                            <tr>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbMI" runat="server" Width="100%" MaxLength="10" Style="text-transform: uppercase"
                                                                        TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("MIDDLE_INITIAL") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 25%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" style="width: 30%" align="right">
                                                        <asp:Label ID="lblLastName" runat="server" Width="100%" Text="Last Name "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 70%">
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("NAME") %>'
                                                                        MaxLength="40">
                                                                    </telerik:RadTextBox>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvLstName" runat="server" ControlToValidate="rtbLastName"
                                                                        ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="vgEnroll"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblLstName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td align="left" valign="top" style="width: 20%">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 5%">
                                                        <asp:Label ID="lblSuffix" Width="100%" runat="server" Text="Suffix "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 10%">
                                                        <telerik:RadComboBox ID="rcbSuffix" runat="server" Width="50%" SelectedValue='<%# Bind("SUFFIX") %>'
                                                            TabIndex="5" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgNotes" runat="server" Height="18px" Width="18px" ToolTip="Notes"
                                                Visible="true" ImageUrl="~/Picture/Notes.png" />&nbsp;&nbsp;
                                        </td>
                                        <td valign="top" style="width: 2%">
                                            <asp:ImageButton ID="imgAttachement" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imageAttach_OnClientClick(this);" />
                                        </td>
                                        <td valign="top" style="width: 16%">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 18%">
                                                        <asp:Label ID="lblGender" runat="server" Width="100%" Text="Gender "></asp:Label>&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" align="left" style="width: 60%; padding-left: 2%">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="50%" SelectedValue='<%# Bind("GENDER") %>'
                                                            TabIndex="6" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 15%">
                                            <table width="100%" cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td align="right" valign="top" style="width: 20%">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB "></asp:Label>&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                                            Width="80%" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            DateInput-TabIndex="7" DbSelectedDate='<%# Bind("BIRTH_DATE") %>'>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 30%; padding-left: 10%;" valign="top">
                                            <table cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td valign="top" align="right" style="width: 41%">
                                                        <asp:Label ID="lblMaritalStatus" Width="100%" runat="server" Text="Marital Status"></asp:Label>&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 60%; padding-left: 2%;">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" Width="60%" runat="server" AutoPostBack="false"
                                                            TabIndex="8" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Filter="StartsWith" SelectedValue='<%# Bind("MARITAL_STATUS") %>'>
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 18%">
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center" colspan="7" style="padding-top: 0.5%">
                                            <telerik:RadButton ID="rbSearch" runat="server" Text="Search" AutoPostBack="false"
                                                OnClientClicked="rbSearch_OnClientClicked" Width="105px">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbtnRXCards" runat="server" Text="RX Cards" AutoPostBack="false"
                                                Width="105px" OnClientClicked="rbtnRXCards_OnClientClicked">
                                            </telerik:RadButton>
                                            <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                TabIndex="9" OnClientClick="return imgBtnSave_OnClientClick(this);" ValidationGroup="vgEnroll"
                                                ImageUrl="~/Picture/Update.gif" />
                                            <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                TabIndex="10" ImageUrl="~/Picture/Cancel.gif" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </InsertItemTemplate>
                <ValidationSettings CommandsToValidate="PeformInsert,Update" ValidationGroup="vgEnroll" />
            </telerik:RadDataForm>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfSelPtyID" runat="server" Value="0" />
<asp:HiddenField ID="hfPartyInsert" runat="server" />
<asp:HiddenField ID="hfSelGrpId" runat="server" />
<asp:Button ID="btnRdfEnroll" runat="server" Style="display: none" />
<asp:EntityDataSource ID="edsParty" runat="server" ConnectionString="name=EmploymentEntities"
    DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="PARTIES" Where="it.pty_id=@P_PTY_ID"
    OnInserting="edsParty_OnInserting" OnUpdating="edsParty_OnUpdating">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfSelPtyID" Name="P_PTY_ID" DbType="Int32" PropertyName="Value" />
    </WhereParameters>
</asp:EntityDataSource>
<UC:ucPartySearch ID="ucPartySearch" runat="server" />
<UC:ucExecuteNote ID="ucExecuteNote" runat="server" />
<UC:ucRxCards ID="ucRxCards" runat="server" />
