<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchEmployee.ascx.vb"
    Inherits="Tools_ucSearchEmployee" %>
<telerik:RadScriptBlock ID="rsbSearchEmp" runat="server">
    <script type="text/jscript">
        var rtbName, rtbDtlFstName, rtbDtlMI, rtbDtlSSN, MaritalSatus, gender;
        var pty_id;
        function ucSearchEmployee() {
            var rgPartyDetails = $find("<%= rgPartyDetails.ClientID %>").get_masterTableView();
            rgPartyDetails.set_dataSource(new Array());
            rgPartyDetails.dataBind();
            $find("<%= rtbLstName.ClientID %>").set_value("");
            $find("<%= rtbFstName.ClientID %>").set_value("");
            $find("<%= rtbAlias.ClientID %>").set_value("");
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rtbZipCode.ClientID %>").set_value("");
            $find("<%= rdpDOB.ClientID %>").set_selectedDate("");
            $find("<%= rwSearch.ClientID %>").show();
            document.getElementById("<%= chkEmployee.ClientID %>").checked = false;
            document.getElementById("<%= chkPatient.ClientID %>").checked = false;
            document.getElementById("<%= chkProvider.ClientID %>").checked = false;
            $find("<%= rtbLstName.ClientID %>").focus();
            clearPartyDetails();
            var hfUcName = document.getElementById("<%= hfUcName.ClientID %>").value;
            if (hfUcName != "") {
                $find("<%= rwSearch.ClientID %>").set_title(hfUcName);
            }
        }

        function clearPartyDetails() {
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rtbDtlFstName.ClientID %>").set_value("");
            $find("<%= rtbDtlMI.ClientID %>").set_value("");
            $find("<%= rtbPtyNum.ClientID %>").set_value("");
            $find("<%= rdpDtlDOB.ClientID %>").set_value("");
            $find("<%= rtbDtlSSN.ClientID %>").set_value("");
        }
        function rbSearchCriteria_OnClientClicked(sender, args) {
            var rtbName = $find("<%= rtbLstName.ClientID %>");
            var rtbFstName = $find("<%= rtbFstName.ClientID %>");
            var rtbAlias = $find("<%= rtbAlias.ClientID %>");
            var rtbSSN = $find("<%= rtbSSN.ClientID %>");
            var rdpDOB = $find("<%= rdpDOB.ClientID %>");
            var rtbZipCode = $find("<%= rtbZipCode.ClientID %>");
            var chkEmployee = "";
            var chkPatient = "";
            var chkProvider = "";
            var DOB = '';

            if (rdpDOB.get_selectedDate() != null) {
                DOB = rdpDOB.get_selectedDate().format("dd-MMM-yyyy");
            }

            if (document.getElementById("<%= chkEmployee.ClientID %>").checked == false) {
                chkEmployee = "N";
            }
            else {
                chkEmployee = "Y";
            }
            if (document.getElementById("<%= chkPatient.ClientID %>").checked == false) {
                chkPatient = "N";
            }
            else {
                chkPatient = "Y";
            }

            if (document.getElementById("<%= chkProvider.ClientID %>").checked == false) {
                chkProvider = "N";
            }
            else {
                chkProvider = "Y";
            }
            if ((rtbName.get_value() == "") && (rtbSSN.get_value() == "") && (rtbFstName.get_value() == "") && (rtbAlias.get_value() == "") && (rtbZipCode.get_value() == "") && (rdpDOB.get_selectedDate() == null)) {
                alert("Please enter Name, Alias, SSN or DOB to search ...");
            }
            else {
                $find("<%= ralpSearchEmp.ClientID %>").show("<%= rgPartyDetails.ClientID %>");
                if (document.getElementById("<%= hfPagevalidator.ClientID %>").value == "Accum_Adjust")
                    wsBackStage.matching_records(document.getElementById("<%= hfFindPtyQryId.ClientID %>").value, rtbSSN.get_value(), rtbName.get_value(), rtbFstName.get_value(), rtbAlias.get_value(), DOB, rtbZipCode.get_value(), chkEmployee, chkProvider, "N", chkPatient, "INSERT", getSearchSuccess, getSearchFailure);
                else
                    wsBackStage.matching_records(document.getElementById("<%= hfFindPtyQryId.ClientID %>").value, rtbSSN.get_value(), rtbName.get_value(), rtbFstName.get_value(), rtbAlias.get_value(), DOB, rtbZipCode.get_value(), chkEmployee, chkProvider, "Y", chkPatient, "INSERT", getSearchSuccess, getSearchFailure);
            }
        }


        function getSearchSuccess(SearchRecord) {
            document.getElementById("<%= hfFindPtyQryId.ClientID %>").value = SearchRecord[0].find_pty_qry
            var rgPartyDetails = $find("<%= rgPartyDetails.ClientID %>").get_masterTableView();
            rgPartyDetails.clearSelectedItems();
            rgPartyDetails.set_dataSource(new Array());
            rgPartyDetails.dataBind();
            if (SearchRecord[0] != undefined) {
                if (SearchRecord[0].ErrMsg == "SUCCESS") {
                    rgPartyDetails.set_dataSource(SearchRecord);
                    rgPartyDetails.dataBind();
                }
                else if (SearchRecord[0].ErrMsg == "NORECORD") {
                    rgPartyDetails.set_dataSource(new Array());
                    rgPartyDetails.dataBind();
                    clearPartyDetails();
                    MaritalSatus = "";
                    gender = "";
                }
                else if (SearchRecord[0].ErrMsg != "NORECORD") {
                    clearPartyDetails();
                    alert(SearchRecord[0].ErrMsg);
                }                
            }
            else {
                alert("Problem in retrieving Search. Please Contact Administrator");
            }
            $find("<%= ralpSearchEmp.ClientID %>").hide("<%= rgPartyDetails.ClientID %>");
        }

        function rgPartyDetails_OnRowSelected(sender, args) {
            pty_id = $find(sender.get_id()).get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pty_id");            
            wsBackStage.party_details(pty_id, getPartyDetails, getSearchFailure);
            if ($find("<%= ralpSearchEmp.ClientID %>") != null) {
                $find("<%= ralpSearchEmp.ClientID %>").hide("<%= rgPartyDetails.ClientID %>");
            }

        }

        function rgPartyDetails_OnGridCreated(sender, args) {
            if ($find("<%= ralpSearchEmp.ClientID %>") != null) {
                $find("<%= ralpSearchEmp.ClientID %>").hide("<%= rgPartyDetails.ClientID %>");
            }
        }


        function getPartyDetails(result) {
            if (result[0].ErrMsg == "SUCCESS") {
                rtbName = $find("<%= rtbName.ClientID %>");
                rtbDtlFstName = $find("<%= rtbDtlFstName.ClientID %>");
                rtbDtlMI = $find("<%= rtbDtlMI.ClientID %>");
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>");
                var rdpDtlDOB = $find("<%= rdpDtlDOB.ClientID %>");
                rtbDtlSSN = $find("<%= rtbDtlSSN.ClientID %>");
                rtbName.set_value(result[0].Name);
                rtbDtlFstName.set_value(result[0].FirstName);
                rtbDtlMI.set_value(result[0].MiddInitial);
                rtbPtyNum.set_value(result[0].PtyNum);
                rtbDtlSSN.set_value(result[0].fid_ssn);
                document.getElementById("<%=lblMemberId.ClientID%>").innerHTML=result[0].member_id
                rdpDtlDOB.set_value(result[0].DOB);
                MaritalSatus = result[0].marital_status;
                gender = result[0].gender;
            }
        }
        function rgPartyDetails_OnRowDataBound(sender, args) {
            if (args.get_item().get_cell("PartyInfo").innerHTML.indexOf("   ") >= -1) {
                args.get_item().get_cell("PartyInfo").innerHTML = args.get_item().get_cell("PartyInfo").innerHTML.replace("   ", "&nbsp;");
            }
            if (args.get_item().get_cell("PartyInfo").innerHTML.indexOf("     ") >= -1) {
                args.get_item().get_cell("PartyInfo").innerHTML = args.get_item().get_cell("PartyInfo").innerHTML.replace("     ", "&nbsp;&nbsp;&nbsp;");
            }

        }

        function rgPartyDetails_OnDataBound(sender, args) {            
            var gridItems = $find("<%=rgPartyDetails.ClientID%>").get_masterTableView().get_dataItems();
            if (gridItems.length > 0) {
                gridItems[0].set_selected(true);
                $find("<%=rgPartyDetails.ClientID%>").get_masterTableView().selectItem($find("<%=rgPartyDetails.ClientID%>").get_masterTableView().get_dataItems()[0].get_element());                
            }
        }

        function getSearchFailure(result) {
            alert(result.get_message());
        }

        function rwSearch_OnClientClose(sender, args) {
            if (document.getElementById("<%= hfFindPtyQryId.ClientID %>").value != "") {
                wsBackStage.matching_records(document.getElementById("<%= hfFindPtyQryId.ClientID %>").value, "", "", "", "", "", "", "", "", "", "", "DELETE", getDeleteSuccess, getSearchFailure);
            }
            clearPartyDetails();
            if ($find("<%= ralpSearchEmp.ClientID %>") != null) {
                $find("<%= ralpSearchEmp.ClientID %>").hide("<%= rgPartyDetails.ClientID %>");
            }
        }

        function getDeleteSuccess(result) {
            document.getElementById("<%= hfFindPtyQryId.ClientID %>").value = "";
            var rgPartyDetails = $find("<%= rgPartyDetails.ClientID %>").get_masterTableView();
            rgPartyDetails.set_dataSource(new Array());
            rgPartyDetails.dataBind();
            $find("<%= rwSearch.ClientID %>").close();
        }

        function rbtnOK_OnClientClicked(sender, args) {
            var pagechecker = document.getElementById("<%= hfPagevalidator.ClientID %>").value;
            var ssn = rtbDtlSSN.get_value();
            var name = rtbName.get_value();
            var member_id = "";
            name = name + " , " + rtbDtlFstName.get_value();
            name = name + " " + rtbDtlMI.get_value();
             if (document.getElementById("<%=lblMemberId.ClientID%>").innerHTML == "null") {
                member_id = "";
            }
            else {
                member_id = document.getElementById("<%=lblMemberId.ClientID%>").innerHTML;
            }
            if (pagechecker == "Patient") {
                ReturnrcbPatientSSN(pty_id, ssn, name);
                $find("<%= rwSearch.ClientID %>").close();
            }
            else if (pagechecker == "RefPhysician") {
                ReturnrcbRefPhysician(pty_id, ssn, name);
                $find("<%= rwSearch.ClientID %>").close();
            }
            else if (pagechecker == "SSOProvider") {
                ReturnrcbSSOProvider(pty_id, ssn, name);
                $find("<%= rwSearch.ClientID %>").close();
            }
            else if (pagechecker == "Hospital") {
                ReturnrcbHospital(pty_id, ssn, name);
                $find("<%= rwSearch.ClientID %>").close();
            }
            else if (pagechecker == "Provider") {
                ReturnrcbProvider(pty_id, ssn, name);
                $find("<%= rwSearch.ClientID %>").close();
            }
            else if (pagechecker == "Accum_Adjust") {
                ReturnSearchEmployee(pty_id, $find("<%= rtbDtlFstName.ClientID %>").get_value(), $find("<%= rtbName.ClientID %>").get_value(), gender, $find("<%= rtbDtlSSN.ClientID %>").get_value(),member_id, MaritalSatus, $find("<%= rdpDtlDOB.ClientID %>").get_value(), $find("<%= rtbDtlMI.ClientID %>").get_value());
                $find("<%= rwSearch.ClientID %>").close();
            }
        }
        function rbtnCancel_OnClientClicked(sender, args) {
            $find("<%= rwSearch.ClientID %>").close();
        }

        function rbButtonSelect_OnClientClicked(sender, args) {     //Added by Karthik on 01-13-17 
            var masterTableView = $find("<%= rgPartyDetails.ClientID %>").get_masterTableView();
            var pty_id;
            if (masterTableView.get_selectedItems().length != 0) {
                if (masterTableView.get_selectedItems()[0].getDataKeyValue("principal_pty_id") == null)
                    pty_id = masterTableView.get_selectedItems()[0].getDataKeyValue("pty_id");
                else
                    pty_id = masterTableView.get_selectedItems()[0].getDataKeyValue("principal_pty_id");
                ucPartySearchReturn(pty_id, '', '', '');
                $find("<%= rwSearch.ClientID %>").close();
            }
        }

    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfFindPtyQryId" runat="server" />
<asp:HiddenField ID="hfPagevalidator" runat="server" />
<asp:HiddenField ID="hfUcName" runat="server" />
<div id="ucSearchEmp" runat="server">
    <table id="tblSearchEmp" runat="server" cellpadding="0" cellspacing="0" width="100%"
        border="0" style="table-layout: fixed;">
        <tr>
            <td>
                <telerik:RadWindow ID="rwSearch" runat="server" Behaviors="Move,Close" Modal="true"
                    Title="Search Employee for Enroll" Width="900px" Height="420px" OnClientClose="rwSearch_OnClientClose">
                    <ContentTemplate>
                        <table id="tblSearchContent" runat="server" cellpadding="0" cellspacing="0" border="0"
                            width="100%">
                            <tr>
                                <td>
                                    <table id="tblSearchCriteria" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                        <tr>
                                            <td style="width: 50px; padding-left: 10px">
                                                <asp:Label ID="lblHdrLstName" runat="server" Text="Last Name"></asp:Label>
                                            </td>
                                            <td style="padding-left: 15px">
                                                <asp:Label ID="lblHdrFstName" runat="server" Text="First Name"></asp:Label>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <asp:Label ID="lblAlias" runat="server" Text="Alias"></asp:Label>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <asp:Label ID="lblSSN" runat="server" Text="SSN/ TIN/ Member ID"></asp:Label>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                            </td>
                                            <td style="padding-left: 5px" colspan="1">
                                                <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 10px">
                                                <telerik:RadTextBox ID="rtbLstName" runat="server" MaxLength="40" Width="150px" TabIndex="1"
                                                    Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 15px">
                                                <telerik:RadTextBox ID="rtbFstName" runat="server" MaxLength="40" Width="150px" TabIndex="2"
                                                    Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 3px">
                                                <telerik:RadTextBox ID="rtbAlias" runat="server" MaxLength="40" Width="100px" TabIndex="3"
                                                    Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 7px">
                                                <telerik:RadTextBox ID="rtbSSN" runat="server" MaxLength="40" Width="100px" TabIndex="4">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <telerik:RadDatePicker ID="rdpDOB" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    Width="100px">
                                                    <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        TabIndex="5">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td style="padding-left: 5px">
                                                <telerik:RadTextBox ID="rtbZipCode" runat="server" MaxLength="40" Width="80px" TabIndex="6"
                                                    Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 3px">
                                                <telerik:RadButton ID="rbSearchCriteria" runat="server" Text="Search" AutoPostBack="false"
                                                    TabIndex="7" OnClientClicked="rbSearchCriteria_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table id="tblPartyDetails" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                        border="0">
                                        <tr>
                                            <td>
                                                <table id="tblParties" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                                    <tr>
                                                        <td align="left" style="padding-left: 10px">
                                                            <asp:Label ID="lblLegHdr" runat="server" Text="Parties"></asp:Label>
                                                            <telerik:RadGrid ID="rgPartyDetails" runat="server" AutoGenerateColumns="false" GridLines="None"
                                                                Width="95%" AllowMultiRowSelection="false" Height="270px" ShowHeader="true">
                                                                <ClientSettings EnableRowHoverStyle="false" EnablePostBackOnRowClick="false">
                                                                    <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="true" />
                                                                    <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" EnableDragToSelectRows="true" />
                                                                    <ClientEvents OnCommand="function(){}" OnRowSelected="rgPartyDetails_OnRowSelected"
                                                                        OnGridCreated="rgPartyDetails_OnGridCreated" OnDataBound="rgPartyDetails_OnDataBound"
                                                                        OnRowDataBound="rgPartyDetails_OnRowDataBound" />
                                                                </ClientSettings>
                                                                <MasterTableView ClientDataKeyNames="pty_id,find_pty_qry,fnd_pty_id,principal_pty_id" ItemStyle-Wrap="false"
                                                                    HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center">
                                                                    <NoRecordsTemplate>
                                                                        <div style="text-align: center">
                                                                            No records to display
                                                                        </div>
                                                                    </NoRecordsTemplate>
                                                                    <Columns>
                                                                        <telerik:GridClientSelectColumn UniqueName="SelectParty" HeaderText="Sel?">
                                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" />
                                                                            <ItemStyle HorizontalAlign="Center" Width="10%" />
                                                                        </telerik:GridClientSelectColumn>
                                                                        <telerik:GridBoundColumn DataField="PartyInfo" HeaderText="Party Info" UniqueName="PartyInfo"
                                                                            ItemStyle-Width="80%" HeaderStyle-Width="80%">
                                                                        </telerik:GridBoundColumn>
                                                                    </Columns>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td>
                                                <table id="tblPtyDtls" runat="server">
                                                    <tr>
                                                        <td>
                                                            <fieldset>
                                                                <legend>
                                                                    <asp:Label ID="lblDtlHdr" runat="server" Text="Details"></asp:Label>
                                                                </legend>
                                                                <table id="tblEmpDetail" runat="server" cellpadding="0" cellspacing="0">
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <asp:Label ID="lblEmpName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <asp:Label ID="lblDtlfstName" runat="server" Text="First Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <telerik:RadTextBox ID="rtbDtlFstName" runat="server" MaxLength="40">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <asp:Label ID="lblMI" runat="server" Text="MI"></asp:Label>
                                                                            &nbsp;&nbsp;&nbsp;
                                                                            <asp:Label ID="lblDtlDOB" runat="server" Text="DOB"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <telerik:RadTextBox ID="rtbDtlMI" runat="server" MaxLength="10" Width="30px">
                                                                            </telerik:RadTextBox>
                                                                            <telerik:RadTextBox ID="rdpDtlDOB" runat="server" MaxLength="10" Width="100px">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <telerik:RadTextBox ID="rtbPtyNum" runat="server" MaxLength="40">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <asp:Label ID="lblDtlSSN" runat="server" Text="SSN/TIN"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="padding-left: 5px">
                                                                            <telerik:RadTextBox ID="rtbDtlSSN" runat="server" MaxLength="40">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="display:none">
                                                                            <asp:label ID="lblMemberId" runat="server" MaxLength="40">
                                                                            </asp:label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </fieldset>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td style="padding-left: 5px">
                                                            <asp:CheckBox ID="chkEmployee" runat="server" Text="Employee only" SkinID="chkNoBold" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td style="padding-left: 5px">
                                                            <asp:CheckBox ID="chkProvider" runat="server" Text="Provider only" SkinID="chkNoBold" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td style="padding-left: 5px">
                                                            <asp:CheckBox ID="chkPatient" runat="server" Text="Patient only" SkinID="chkNoBold" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td align="center" colspan="4">
                                    <telerik:RadButton ID="rbtnOK" runat="server" Text="OK" AutoPostBack="false" OnClientClicked="rbtnOK_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbtnCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                        OnClientClicked="rbtnCancel_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbButtonSelect" runat="server" Text="Select Employee" AutoPostBack="false"
                                        OnClientClicked="rbButtonSelect_OnClientClicked" Visible="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
</div>
<telerik:RadAjaxLoadingPanel ID="ralpSearchEmp" runat="server">
</telerik:RadAjaxLoadingPanel>
