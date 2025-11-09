<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPMStudent.ascx.vb"
    Inherits="ucPMStudent" %>
<asp:HiddenField ID="hfStuID" runat="server" />
<asp:HiddenField ID="hfClassType" runat="server" />
<asp:HiddenField ID="hfGrpID" runat="server" />
<asp:HiddenField ID="hfAddID" runat="server" />
<asp:HiddenField ID="hfPtyID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpAddStudent" runat="server">
</telerik:RadAjaxLoadingPanel>
<%--<telerik:RadAjaxManagerProxy ID="rampAddStudent" runat="server">
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="tblAddPMStudent">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblAddPMStudent" LoadingPanelID="ralpAddStudent" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
</telerik:RadAjaxManagerProxy>--%>
<telerik:RadScriptBlock ID="rsbAddStudent" runat="server">
    <script type="text/javascript">
        var selEmp;

        function ucPMStudent(page_mode) {
            $find("<%= ralpAddStudent.ClientID %>").show("<%= tblAddPMStudent.ClientID %>");
            wsPMSystem.GetStudentInfo(document.getElementById("<%= hfStuID.ClientID %>").value,
            function GetStudentInfoSuccess(result) {
                selEmp = result;
                $find("<%= rtbStudentId.ClientID %>").set_value(result[0].StudentID);
                $find("<%= rtbEmail.ClientID %>").set_value(result[0].EmpEmail);
                $find("<%= rtbFirstName.ClientID %>").set_value(result[0].FirstName);
                $find("<%= rtbMiddleName.ClientID %>").set_value(result[0].MiddleInitial);
                $find("<%= rtbLastName.ClientID %>").set_value(result[0].LastName);
                $find("<%= rtbSuffix.ClientID %>").set_value(result[0].Suffix);
                $find("<%= rtbDOB.ClientID %>").set_value(result[0].BirthDate);
                $find("<%= rmtbMaskSSN.ClientID %>").set_value(result[0].FIDSSN);
                $find("<%= rtbGender.ClientID %>").set_value((result[0].Gender == "M") ? "MALE" : "FEMALE");
                $find("<%= rtbMaritalStatus.ClientID %>").set_value(result[0].MaritalStatus);
                $find("<%= rtbEnrollmentDate.ClientID %>").set_value(result[0].HireDate);
                $find("<%= rtbEnrollmentType.ClientID %>").set_value(result[0].EnrollmentType);
                $find("<%= rtbSchoolofStudy.ClientID %>").set_value(result[0].SchoolOfStudy);
                $find("<%= rtbOnCampusHousing.ClientID %>").set_value(result[0].OnCampHousing);
                $find("<%= rtbClass.ClientID %>").set_value(result[0].StudentClass);
                $find("<%= rtbAdminTPAFlag.ClientID %>").set_value(result[0].EDHAdminTPAFlag);
                document.getElementById("<%= chkInterFlag.ClientID %>").checked = (result[0].InternationalStuFlag == "Y");
                $find("<%= rtbAddress1.ClientID %>").set_value(result[0].Address1);
                $find("<%= rtbAddress2.ClientID %>").set_value(result[0].Address2);
                $find("<%= rtbCity.ClientID %>").set_value(result[0].City);
                if ($find("<%= rcbState.ClientID %>").findItemByValue(result[0].PayrollStateID) != null)
                    $find("<%= rcbState.ClientID %>").findItemByValue(result[0].PayrollStateID).select();
                $find("<%= rtbZipCode.ClientID %>").set_value(result[0].Zip);
                $find("<%= rtbHomePhoneNo.ClientID %>").set_value(result[0].HomePhone);
                $find("<%= rtbMobilePhoneNo.ClientID %>").set_value(result[0].Cell);
                $find("<%= rtbHCChartNumber.ClientID %>").set_value(result[0].HCChartNo);
                $find("<%= rtbHCNotes.ClientID %>").set_value(result[0].HCNotes);
                $find("<%= rtbPreferredProvider.ClientID %>").set_value(result[0].Provider);
               
                if (page_mode == "View") {
                    document.getElementById("<%= Cancel.ClientID %>").style.display = "none";
                    $find("<%= rtbAddress1.ClientID %>").disable();
                    $find("<%= rtbAddress2.ClientID %>").disable();
                    $find("<%= rtbCity.ClientID %>").disable();
                    $find("<%= rtbZipCode.ClientID %>").disable();
                    $find("<%= rcbState.ClientID %>").disable();
                    document.getElementById("<%= trAddress.ClientID %>").style.background = "none";
                    document.getElementById("<%= trCity.ClientID %>").style.background = "none";
                    document.getElementById("<%= trZipCode.ClientID %>").style.background = "none";
                }
                else {
                    $find("<%= rtbAddress1.ClientID %>").enable();
                    $find("<%= rtbAddress2.ClientID %>").enable();
                    $find("<%= rtbCity.ClientID %>").enable();
                    $find("<%= rtbZipCode.ClientID %>").enable();
                    $find("<%= rcbState.ClientID %>").enable();
                }

                document.getElementById("<%= hfAddID.ClientID %>").value = result[0].AddID;
                document.getElementById("<%= hfPtyID.ClientID %>").value = result[0].PtyID;
                $find("<%= ralpAddStudent.ClientID %>").hide("<%= tblAddPMStudent.ClientID %>");
            }
            , function GetStudentInfoFailure(result) {
                $find("<%= ralpAddStudent.ClientID %>").hide("<%= tblAddPMStudent.ClientID %>");
                alert(result.get_message());
            });
        }

        function rbSave_OnClientClicked(sender, args) {
            if ($find("<%= rtbAddress1.ClientID %>").get_value() == "") {
                alert("Please enter Address Line 1.");
                return false;
            }

            if ($find("<%= rtbCity.ClientID %>").get_value() == "") {
                alert("Please enter City.");
                return false;
            }

            if ($find("<%= rcbState.ClientID %>").get_value() == "0") {
                alert("Please select State.");
                return false;
            }

            if ($find("<%= rtbZipCode.ClientID %>").get_value() == "") {
                alert("Please enter Zip.");
                return false;
            }

            $find("<%= ralpAddStudent.ClientID %>").show("<%= tblAddPMStudent.ClientID %>");
            var oldAddress2 = (selEmp[0].Address2 == null) ? "" : selEmp[0].Address2;

            if ((selEmp[0].Address1 != $find("<%= rtbAddress1.ClientID %>").get_value()) || (oldAddress2 != $find("<%= rtbAddress2.ClientID %>").get_value()) || (selEmp[0].City != $find("<%= rtbCity.ClientID %>").get_value())
            || (selEmp[0].PayrollStateID != $find("<%= rcbState.ClientID %>").get_value()) || (selEmp[0].Zip != $find("<%= rtbZipCode.ClientID %>").get_value())) {

                wsPMSystem.UpdateStudentInfo(selEmp[0].AddID, $find("<%= rcbState.ClientID %>").get_value(), $find("<%= rtbAddress1.ClientID %>").get_value(), $find("<%= rtbAddress2.ClientID %>").get_value()
            , $find("<%= rtbCity.ClientID %>").get_value(), $find("<%= rtbZipCode.ClientID %>").get_value(), selEmp[0].PtyID
            , function UpdateStudentInfoSuccess(result) {
                $find("<%= ralpAddStudent.ClientID %>").hide("<%= tblAddPMStudent.ClientID %>");
                if (result != "SUCCESS") {
                    alert(result);
                }
            },
            function UpdateStudentInfoFailure(result) {
                $find("<%= ralpAddStudent.ClientID %>").hide("<%= tblAddPMStudent.ClientID %>");
                alert(result.get_message());
            });
            }
            else {
                $find("<%= ralpAddStudent.ClientID %>").hide("<%= tblAddPMStudent.ClientID %>");
                alert("No changes to save");
            }
        }

        //        function EraseErrMsg() {
        //            document.getElementById('<=lblerrMsg.ClientID%>').innerText = "";
        //        }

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

        //        function RedirectPage(PageToNavigate) {
        //            var status = confirm('Are you sure want to Cancel?');
        //            if (status == true) {
        //                var url = location.href;
        //                var urlparts = url.split("/");
        //                var refloc = '';
        //                if (urlparts[2].substr(9, 1) == ":") {
        //                    refloc = "/" + urlparts[3];
        //                }
        //                window.location = urlparts[0] + "//" + urlparts[2] + refloc + "/" + PageToNavigate;
        //            }
        //            else {
        //                return false;
        //            }
        //        }

        function CancelConfirmation(button, args) {
            var status = confirm('Are you sure you want to cancel?');
            if (status == true) {
                if (typeof ucPMStudentClose == 'function')
                    button.set_autoPostBack(false);
                ucPMStudentClose();
            }
            else {
                button.set_autoPostBack(false);
            }
            return false;
        }


        function RestrictEnterKey(sender, args) {
            if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                args.set_cancel(true);
            }
        }

        //        function cvSSN_ClientValidationFunction(sender, args) {
        //            var cusFlag = true;
        //            var cvSSN = sender.id;
        //            var rmtbMaskSSN = $find(cvSSN.replace("cvSSN", "rmtbMaskSSN")).get_value();
        //            if (parseInt(rmtbMaskSSN.length) != 9) {
        //                cusFlag = false;
        //            }
        //            if (cusFlag == false) {
        //                args.IsValid = false;
        //            }
        //            else {
        //                args.IsValid = true;
        //            }
        //        }         
    </script>
</telerik:RadScriptBlock>
<div runat="server" id="DivStudent">
    <style id="Style1" type="text/css" runat="server">
        .rntbTextAlign
        {
            text-align: right;
        }
        
        .ruFakeInput
        {
            display: none;
        }
        
        .ruBrowse
        {
            width: 90px !important;
            text-decoration: underline !important;
            background: none !important;
            color: #0000ff !important;
        }
        .RadUpload .ruBrowse
        {
            margin-left: -8px !important;
            font-weight: bold;
        }
    </style>
</div>
<table border="0" id="tblAddPMStudent" runat="server" class="clsTdBorderTxt" cellspacing="0"
    cellpadding="0" style="margin-left: 2px; width: 734px">
    <tr>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblStudentId" runat="server" Style="vertical-align: middle" Text="Student ID :  "></asp:Label>
        </td>
        <td colspan="1" style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbStudentId" runat="server" MaxLength="20" Text='<%#bind("STUDENT_ID")%>'
                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Width="156px"
                ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManStudentId" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvStudentId" runat="server" ControlToValidate="rtbStudentId"
                Display="None" ErrorMessage="Please enter Student ID" Font-Size="8pt" ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblEmail" runat="server" Style="vertical-align: middle" Text="Email :  "
                Width="134px"></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbEmail" runat="server" MaxLength="60" Text='<%#bind("email")%>'
                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Width="156px"
                ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManEmail" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*"></asp:Label>
            <%--  <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="rtbEmail"
                Display="None" ErrorMessage="Please enter Email" Font-Size="8pt" ValidationGroup="Validate"></asp:RequiredFieldValidator>
            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="rtbEmail"
                Display="None" ErrorMessage="Please enter Email in correct format" Font-Names="Verdana"
                Font-Size="8pt" ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"
                ValidationGroup="Validate"></asp:RegularExpressionValidator>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblFirstName" runat="server" Style="vertical-align: middle" Text="First Name :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbFirstName" runat="server" Columns="2" MaxLength="40" Style="vertical-align: middle"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Text='<%#bind("first_name")%>'
                Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManFirstName" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*"></asp:Label><%--<asp:RequiredFieldValidator ID="rfvFirstName" runat="server"
                    ControlToValidate="rtbFirstName" Display="None" ErrorMessage="Please enter First Name"
                    Font-Size="8pt" ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblMiddleName" runat="server" Style="vertical-align: middle" Text="Middle Initial :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbMiddleName" runat="server" MaxLength="10" Style="vertical-align: middle"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Text='<%#bind("middle_initial")%>'
                Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblLastName" runat="server" Height="16px" Style="vertical-align: middle"
                Text="Last Name :  " Width="90px"></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbLastName" runat="server" MaxLength="40" Style="vertical-align: middle"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Text='<%#bind("last_name")%>'
                ValidationGroup="validate" Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManLastName" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                Display="None" ErrorMessage="Please enter Last Name" Font-Size="8pt" Height="13px"
                ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblSuffix" runat="server" Style="vertical-align: middle" Text="Suffix :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbSuffix" runat="server" MaxLength="40" Style="vertical-align: middle"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Text='<%# Bind("SUFFIX")%>'
                ValidationGroup="validate" Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbSuffix" runat="server" DataValueField='<%# Bind("SUFFIX") %>'
                Width="160px">
                <Items>
                    <telerik:RadComboBoxItem Selected="true" />
                    <telerik:RadComboBoxItem Text="II" Value="II" />
                    <telerik:RadComboBoxItem Text="III" Value="III" />
                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                    <telerik:RadComboBoxItem Text="V" Value="V" />
                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                </Items>
            </telerik:RadComboBox>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px;">
            <asp:Label ID="lblBirthDate" runat="server" Style="vertical-align: middle" Width="157px"
                Text="Date of Birth :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbDOB" runat="server" MaxLength="40" Style="vertical-align: middle"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ValidationGroup="validate"
                Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            <%--<telerik:RadDatePicker ID="rdpDOB" runat="server" Width="160px" AutoPostBack="false"
                DateInput-DateFormat="MM-dd-yyyy" MinDate="01-01-1900">
                <DateInput ID="diBirthDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                </DateInput>
            </telerik:RadDatePicker>--%>
            &nbsp;<asp:Label ID="lblManBirthDate" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*"> </asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvDOB" runat="server" ControlToValidate="rdpDOB"
                ErrorMessage="Please enter Date of Birth" Display="None" ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
        <td style="padding-left: 4px; width: 150px; height: 30px">
            <asp:Label ID="lblSocialSecurityNo" runat="server" Style="vertical-align: middle"
                Width="150px" Text="SSN :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 280px; height: 30px">
            <telerik:RadTextBox ID="rmtbMaskSSN" runat="server" MaxLength="12" Width="156px"
                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                Text='<%# IIF(Eval("fid_ssn") = "999999999", "", Eval("fid_ssn")) %>'>
            </telerik:RadTextBox>
            <%-- <asp:RegularExpressionValidator ID="reSSN" runat="server" ControlToValidate="rmtbMaskSSN"
                Display="None" ErrorMessage="Please enter SSN  in correct format" Font-Names="Verdana"
                Font-Size="8pt" ValidationExpression="^\d+$" ValidationGroup="Validate"></asp:RegularExpressionValidator>
            <asp:CustomValidator ID="cvSSN" runat="server" ClientValidationFunction="cvSSN_ClientValidationFunction"
                ErrorMessage="SSN should be 9 digits" Display="None" ValidationGroup="Validate"
                ControlToValidate="rmtbMaskSSN" Font-Size="8pt">
            </asp:CustomValidator--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblGender" runat="server" Style="vertical-align: middle" Text="Gender :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbGender" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbGender" runat="server" DataValueField="GENDER" DataTextField="GENDER"
                Width="160px">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                    <telerik:RadComboBoxItem Text="MALE" Value="MALE" />
                    <telerik:RadComboBoxItem Text="FEMALE" Value="FEMALE" />
                </Items>
            </telerik:RadComboBox>--%>
            &nbsp;<asp:Label ID="lblManGender" runat="server" ForeColor="Red" Text="*" Width="9px"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvGender" runat="server" ControlToValidate="rcbGender"
                Display="None" ErrorMessage="Please select Gender" Font-Size="8pt" InitialValue="Select"
                ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblMaritalStatus" runat="server" Style="vertical-align: middle" Text="Marital Status :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbMaritalStatus" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbMaritalStatus" runat="server" DataValueField='<%# Bind("MARITAL_STATUS") %>'
                Width="160px" AutoPostBack="false">
                <Items>
                    <telerik:RadComboBoxItem Value="0" Text="Select" Selected="true" />
                    <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                    <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                    <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                    <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                    <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                    <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                </Items>
            </telerik:RadComboBox>--%>
            &nbsp;<asp:Label ID="lblManMaritalStatus" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvMaritalStatus" runat="server" ControlToValidate="rcbMaritalStatus"
                Display="None" ErrorMessage="Please select Marital Status" Font-Size="8pt" InitialValue="Select"
                ValidationGroup="Validate">
            </asp:RequiredFieldValidator>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblEnrollmentDate" runat="server" Style="vertical-align: middle" Text="Enrollment Date :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbEnrollmentDate" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# String.Format("{0:MM-dd-yyyy}", Eval("hire_date"))%>'>
            </telerik:RadTextBox>
            <%--<telerik:RadDatePicker ID="rdpEnrollmentDate" runat="server" Width="160px" AutoPostBack="false"
                MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                <Calendar ID="cldnEnrollmentDate" runat="server">
                    <SpecialDays>
                        <telerik:RadCalendarDay Repeatable="Today" />
                    </SpecialDays>
                </Calendar>
                <DateInput ID="diEnrollDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                </DateInput>
            </telerik:RadDatePicker>--%>
            &nbsp;<asp:Label ID="lblManEnrollmentDate" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*"> </asp:Label>
            <%-- <asp:RequiredFieldValidator ID="rfvEnrollmentDate" runat="server" ControlToValidate="rdpEnrollmentDate"
                ErrorMessage="Please enter Enrollment Date" Display="None" ValidationGroup="Validate"></asp:RequiredFieldValidator>
            <asp:CompareValidator ID="cvEnrollmentDate" runat="server" ControlToValidate="rdpDOB"
                Operator="LessThan" Display="None" ValidationGroup="Validate" Type="Date" ControlToCompare="rdpEnrollmentDate"
                ErrorMessage="Enrollment Date should not be less than Birth Date"></asp:CompareValidator>--%>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblEnrollmentType" runat="server" Style="vertical-align: middle" Text="Enrollment Type :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbEnrollmentType" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("enrollment_type")%>'>
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbEnrollmentType" runat="server" AutoPostBack="false" Width="160px">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                    <telerik:RadComboBoxItem Text="Full-time" Value="FULL-TIME" />
                    <telerik:RadComboBoxItem Text="Part-time" Value="PART-TIME" />
                </Items>
            </telerik:RadComboBox>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblSchoolofStudy" runat="server" Style="vertical-align: middle" Text="School of Study :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbSchoolofStudy" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("SchOfStudy")%>'>
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbSchoolofStudy" runat="server" AutoPostBack="false" Width="160px"
                DataTextField="schoolofstudy" AppendDataBoundItems="true" DataValueField="sch_of_stu_id"
                DataSourceID="sdsSchoolofStudy">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                </Items>
            </telerik:RadComboBox>--%>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblOnCampusHousing" runat="server" Style="vertical-align: middle"
                Text="On Campus Housing :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbOnCampusHousing" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("OnCampHouse")%>'>
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbOnCampusHousing" runat="server" AutoPostBack="false"
                DataTextField="oncampushousing" AppendDataBoundItems="true" DataValueField="on_camp_hou_id"
                Width="160px" DataSourceID="sdsOnCampusHousing">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                </Items>
            </telerik:RadComboBox>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px; width: 140px;">
            <asp:Label ID="lblInterflag" runat="server" Style="vertical-align: middle" Text="International Student?"></asp:Label>
        </td>
        <td align="left" style="width: 290px; height: 30px; padding-left: 0px;">
            <asp:CheckBox ID="chkInterFlag" runat="server" AutoPostBack="false" Width="50px"
                onclick="javascript:return false;" Checked='<%# IIF(Eval("international_student_flag") = "Y", "True", "False") %>' />
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblClass" runat="server" Style="vertical-align: middle" Text="Class :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 280px; height: 30px;">
            <telerik:RadTextBox ID="rtbClass" runat="server" Width="160px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("StuClass")%>'>
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbClass" runat="server" AppendDataBoundItems="true" DataSourceID="sdsClassification"
                DataTextField="class_name" DataValueField="stu_class_id" Width="160px">
                <Items>
                    <telerik:RadComboBoxItem Value="Select" Text="Select" Selected="true" />
                </Items>
            </telerik:RadComboBox>--%>
            &nbsp;<asp:Label ID="lblManClassification" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvClassification" runat="server" ControlToValidate="rcbClass"
                Display="None" ErrorMessage="Please select Class" Font-Size="8pt" InitialValue="Select"
                ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
    </tr>
    <tr style="display: none;">
        <td style="padding-left: 4px; height: 30px; border-bottom: #cbdff2 1px solid;">
        </td>
        <td style="padding-left: 2px; width: 290px; height: 30px; border-bottom: #cbdff2 1px solid;">
        </td>
        <td style="padding-left: 2px; width: 150px; height: 30px; border-bottom: #cbdff2 1px solid;">
            <asp:Label ID="lblAdminTPAFlag" runat="server" Style="vertical-align: middle" Text="EDH Administrated TPA?"
                Visible="false"></asp:Label>
        </td>
        <td style="padding-left: 2px; width: 280px; height: 30px; border-bottom: #cbdff2 1px solid;">
            <telerik:RadTextBox ID="rtbAdminTPAFlag" runat="server" Width="162px" onkeydown="PreventBackSpaceTemp(this, event);"
                ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# IIF(Eval("EDH_ADMINISTRATED_TPA_FLAG") = "Y", "Yes", "No") %>'>
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbAdminTPAFlag" runat="server" DataValueField="EDH_ADMINISTRATED_TPA_FLAG"
                Width="162px" Visible="false">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                    <telerik:RadComboBoxItem Text="Yes" Value="Yes" />
                    <telerik:RadComboBoxItem Text="No" Value="No" />
                </Items>
            </telerik:RadComboBox>--%>
            &nbsp;&nbsp;<asp:Label ID="lblManAdminTPAFlag" runat="server" ForeColor="Red" Text="*"
                Width="9px" Visible="false"></asp:Label>
            <%--<asp:RequiredFieldValidator ID="rfvAdminTPAFlag" runat="server" ControlToValidate="rcbAdminTPAFlag"
                Display="None" ErrorMessage="Please enter the EDH Administrated TPA Flag" Font-Size="8pt"
                InitialValue="Select" ValidationGroup="Validate"></asp:RequiredFieldValidator>--%>
        </td>
    </tr>
    <tr id="trAddress" runat="server" style="background-color: Aqua;">
        <td style="padding-left: 4px; height: 30px; padding-top: 5px;">
            <asp:Label ID="lblAddress1" runat="server" Style="vertical-align: middle" Text="Address Line 1 :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px; padding-top: 5px;">
            <telerik:RadTextBox ID="rtbAddress1" runat="server" MaxLength="60" Text='<%#bind("address1")%>'
                TabIndex="31" Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManAddress1" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label><br />
            <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                Display="None" ErrorMessage="Please enter Address Line 1" Font-Size="8pt" ValidationGroup="Validate"
                Width="104px"></asp:RequiredFieldValidator>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px; padding-top: 5px;">
            <asp:Label ID="lblAddress2" runat="server" Style="vertical-align: middle" Text="Address Line 2 :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px; padding-top: 5px;">
            <telerik:RadTextBox ID="rtbAddress2" runat="server" MaxLength="60" Text='<%#bind("address2")%>'
                TabIndex="32" Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
        </td>
    </tr>
    <tr id="trCity" runat="server" style="background-color: Aqua;">
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblCity" runat="server" Style="vertical-align: middle" Text="City :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" Text='<%#bind("city")%>'
                TabIndex="33" Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManCity" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                Display="None" ErrorMessage="Please enter City" Font-Size="8pt" ValidationGroup="Validate"></asp:RequiredFieldValidator>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblState" runat="server" Style="vertical-align: middle" Text="State :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadComboBox ID="rcbState" runat="server" AppendDataBoundItems="true" DataSourceID="sdsState"
                TabIndex="34" DataTextField="STATE_NAME" DataValueField="payroll_state_id" Width="160px">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="0" Selected="true" />
                </Items>
            </telerik:RadComboBox>
            &nbsp;<asp:Label ID="lblManState" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbState"
                Display="None" ErrorMessage="Please select State" Font-Size="8pt" InitialValue="Select"
                ValidationGroup="Validate"></asp:RequiredFieldValidator>
        </td>
    </tr>
    <tr id="trZipCode" runat="server" style="background-color: Aqua;">
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblZipCode" runat="server" Style="vertical-align: middle" Text="Zip :  "></asp:Label>
        </td>
        <td valign="middle" style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbZipCode" runat="server" MaxLength="10" Text='<%#bind("zip")%>'
                TabIndex="35" Width="156px" ClientEvents-OnKeyPress="RestrictEnterKey">
            </telerik:RadTextBox>
            &nbsp;<asp:Label ID="lblManZipCode" runat="server" ForeColor="Red" Style="vertical-align: middle"
                Text="*" Width="9px"></asp:Label>
            <asp:RequiredFieldValidator ID="rfvZipCode" runat="server" ControlToValidate="rtbZipCode"
                Display="None" ErrorMessage="Please enter Zip" Font-Size="8pt" ValidationGroup="Validate"
                Width="71px">
            </asp:RequiredFieldValidator>
            <asp:RegularExpressionValidator ID="revZipCode" runat="server" ControlToValidate="rtbZipCode"
                Display="None" ErrorMessage="Please enter the correct Zip" Font-Names="Verdana"
                Font-Size="8pt" ValidationExpression="^(\d{5}-\d{4}|\d{5}|\d{9})$|^([a-zA-Z]\d[a-zA-Z] \d[a-zA-Z]\d)$"
                ValidationGroup="Validate">
            </asp:RegularExpressionValidator>
        </td>
        <td>
        </td>
        <td>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px;">
            <asp:Label ID="lblHomePhoneNo" runat="server" Style="vertical-align: middle" Text="Home Phone :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px;">
            <telerik:RadTextBox ID="rtbHomePhoneNo" runat="server" MaxLength="10" Width="156px"
                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 150px;">
            <asp:Label ID="lblMobilePhoneNo" runat="server" Style="vertical-align: middle" Text="Mobile Phone :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px;">
            <telerik:RadTextBox ID="rtbMobilePhoneNo" runat="server" MaxLength="10" Width="156px"
                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblHCChartNumber" runat="server" Style="vertical-align: middle" Text="HC Chart Number :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; width: 290px; height: 30px">
            <telerik:RadTextBox ID="rtbHCChartNumber" runat="server" MaxLength="30" Width="156px"
                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
        </td>
        <td style="padding-left: 4px; height: 30px">
            <asp:Label ID="lblPreferredProvider" runat="server" Style="vertical-align: middle"
                Text="Preferred Provider :  "></asp:Label>
        </td>
        <td style="padding-left: 4px; height: 30px; width: 280px">
            <telerik:RadTextBox ID="rtbPreferredProvider" runat="server" MaxLength="30" Width="160px"
                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
            <%--<telerik:RadComboBox ID="rcbPreferredProvider" runat="server" Width="160px" AutoPostBack="false"
                DataTextField="preferred_provider" AppendDataBoundItems="true" DataValueField="pm_res_id"
                DataSourceID="sdsPreferredProvider">
                <Items>
                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                </Items>
            </telerik:RadComboBox>--%>
        </td>
    </tr>
    <tr>
        <td style="padding-left: 4px; padding-top: 3px; height: 30px">
            <asp:Label ID="lblHCNotes" runat="server" Style="vertical-align: top" Text="HC Notes :  "></asp:Label>
        </td>
        <td colspan="3" style="padding-left: 4px; padding-top: 3px; height: 30px">
            <telerik:RadTextBox ID="rtbHCNotes" runat="server" MaxLength="4000" Width="522px"
                TextMode="MultiLine" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
        </td>
    </tr>
    <tr>
        <td align="center" colspan="4" id="Cancel" runat="server">
            <table cellpadding="0" cellspacing="0" border="0" class="clsTdBorder">
                <tr>
                    <td align="center" colspan="4" style="height: 30px">
                        <telerik:RadButton ID="rbSave" runat="server" Text="Save" Width="50px" ValidationGroup="Validate"
                            TabIndex="36" AutoPostBack="false" OnClientClicked="rbSave_OnClientClicked">
                        </telerik:RadButton>
                        &nbsp;
                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="50px" OnClientClicked="CancelConfirmation"
                            TabIndex="37" AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                </tr>
                <%--<tr>
                    <td>
                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                        <asp:ValidationSummary ID="vsError" runat="server" Font-Bold="True" Font-Names="Verdana"
                            Font-Size="8pt" Style="text-align: justify" ValidationGroup="Validate" ForeColor="Red" />
                    </td>
                </tr>--%>
            </table>
        </td>
    </tr>
</table>
<%--<asp:SqlDataSource ID="sdsSchoolofStudy" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	description as schoolofstudy
	, sch_of_stu_id 
FROM 
	school_of_study
WHERE
	grp_id= :P_GRP_ID 
    AND display_flag='Y' 
ORDER BY
	schoolofstudy ">
    <SelectParameters>
       <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGrpID" PropertyName="Value" />
    </SelectParameters>
</asp:SqlDataSource>--%>
<%--<asp:SqlDataSource ID="sdsOnCampusHousing" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	description as oncampushousing
	, on_camp_hou_id    
FROM 
	on_campus_housing 
WHERE 
	grp_id= :P_GRP_ID 
    AND  display_flag ='Y'
ORDER BY
	oncampushousing">
    <SelectParameters>
        <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGrpID" PropertyName="Value" />
    </SelectParameters>
</asp:SqlDataSource>--%>
<%--<asp:SqlDataSource ID="sdsClassification" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	    sc.description          class_name 
	    , sc.stu_class_id
        , sc.display_seq        disp_seq
        , 'N'                   gray_flag
    FROM
	    student_classifications sc
    WHERE
        sc.class_type= :P_CLASS_TYPE
    UNION
    SELECT
	    sc.description          class_name 
	    , sc.stu_class_id
        , sc.display_seq        disp_seq
        , 'Y'                   gray_flag
    FROM
	    student_classifications sc
        JOIn students           s   ON (s.stu_class_id = sc.stu_class_id)
    WHERE
        s.stu_id = :P_STU_ID
        AND NOT EXISTS
            (
                SELECT 
                    1
                FROM
	                student_classifications sc1
                WHERE
                    sc1.class_type= :P_CLASS_TYPE                    
	                AND sc1.stu_class_id = s.stu_class_id 
            )
    ORDER BY
	    disp_seq
    ">
    <SelectParameters>
        <asp:ControlParameter Name="P_CLASS_TYPE" ControlID="hfClassType" PropertyName="Value" />
        <asp:ControlParameter Name="P_STU_ID" ControlID="hfStuID" PropertyName="Value" />
    </SelectParameters>
</asp:SqlDataSource>--%>
<asp:SqlDataSource ID="sdsState" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	state_name||' '||'('||state_code||')' as state_name 
	, payroll_state_id
FROM 
	payroll_states 
ORDER BY 

	state_name"></asp:SqlDataSource>
<%--<asp:SqlDataSource ID="sdsPreferredProvider" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
	first_name||' '||middle_initial||' '||name||' '||title as preferred_provider
	, pm_res_id    
FROM
	pm_resources
WHERE
	resource_type='P' AND grp_id= :P_GRP_ID 
    AND display_flag='Y'
ORDER BY 
	preferred_provider">
    <SelectParameters>
        <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGrpID" PropertyName="Value" />
    </SelectParameters>
</asp:SqlDataSource>--%>
