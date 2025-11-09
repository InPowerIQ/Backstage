<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReinsuranceReport.ascx.vb"
    Inherits="Tools_ReinsuranceReport" %>
<telerik:RadAjaxLoadingPanel ID="ralpReinsuranceReport" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadAjaxManager ID="ramReinsuranceReport" runat="server">
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="tblReinsuranceReport">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblReinsuranceReport" LoadingPanelID="ralpReinsuranceReport" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
</telerik:RadAjaxManager>
<telerik:RadScriptBlock ID="rsbReinsReport" runat="server">
    <script type="text/javascript" language="javascript">
        var alertFlag = "YES"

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

        function RadComboBox_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                $find("<%= rtbDescription.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                $find("<%= rdiEffDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("effective_date"));
                $find("<%= rdiTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("termination_date"));
                document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                document.getElementById("<%= hfRagID.ClientID %>").value = "";
                $find("<%= rcbGroupNum.ClientID %>").get_items().clear();
                $find("<%= rcbGroupNum.ClientID %>").clearSelection();
                $find("<%= rtbGrpName.ClientID %>").set_value("");
                $find("<%= rdiIncEffDate.ClientID %>").set_value("");
                $find("<%= rdiIncTermDate.ClientID %>").set_value("");
                $find("<%= rdiPaidEffDate.ClientID %>").set_value("");
                $find("<%= rdiPaidTermDate.ClientID %>").set_value("");
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value != "PatientSpecificReport" && document.getElementById("<%= hfCallingProgram.ClientID %>").value != "RiskPoolPremiumReport") {
                    $find("<%= rtbLastRunBy.ClientID %>").set_value("");
                    $find("<%= rdiLastRunDate.ClientID %>").set_value("");
                }
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value == "PatientSpecificReport" || document.getElementById("<%= hfCallingProgram.ClientID %>").value == "RiskPoolClaimsReport") {
                    $find("<%= rcbPatientName.ClientID %>").clearSelection();
                    $find("<%= rcbPatientName.ClientID %>").get_items().clear();
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }
            }
        }

        function rcbCarrier_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbDescription.ClientID %>").set_value("");
                $find("<%= rdiEffDate.ClientID %>").set_value("");
                $find("<%= rdiTermDate.ClientID %>").set_value("");
                document.getElementById("<%= hfTryID.ClientID %>").value = "";
                document.getElementById("<%= hfRagID.ClientID %>").value = "";
                var combobox = $find("<%= rcbGroupNum.ClientID %>");
                combobox.get_items().clear();
                combobox.clearSelection();
                $find("<%= rtbGrpName.ClientID %>").set_value("");
                $find("<%= rdiIncEffDate.ClientID %>").set_value("");
                $find("<%= rdiIncTermDate.ClientID %>").set_value("");
                $find("<%= rdiPaidEffDate.ClientID %>").set_value("");
                $find("<%= rdiPaidTermDate.ClientID %>").set_value("");
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value != "PatientSpecificReport" && document.getElementById("<%= hfCallingProgram.ClientID %>").value != "RiskPoolPremiumReport") {
                    $find("<%= rtbLastRunBy.ClientID %>").set_value("");
                    $find("<%= rdiLastRunDate.ClientID %>").set_value("");
                }
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value == "PatientSpecificReport" || document.getElementById("<%= hfCallingProgram.ClientID %>").value == "RiskPoolClaimsReport") {
                    $find("<%= rcbPatientName.ClientID %>").clearSelection();
                    $find("<%= rcbPatientName.ClientID %>").get_items().clear();
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }
            }
        }

        function rcbCarrier_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["PageName"] = document.getElementById("<%= hfCallingProgram.ClientID %>").value;
        }

        function rcbGroupNum_OnClientDropDownOpening(sender, args) {
            if ($find(sender.get_id().replace("rcbGroupNum", "rcbCarrier")).get_value() == "") {
                alert("Please select the Carrier Name");
                sender.clearSelection();
                args.set_cancel(true);
            }
        }

        function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                document.getElementById("<%= hfRagID.ClientID %>").value = sender.get_value();
                $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                $find("<%= rdiIncEffDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("incurred_effective_date"));
                $find("<%= rdiIncTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("incurred_term_date"));
                $find("<%= rdiPaidEffDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("paid_effective_date"));
                $find("<%= rdiPaidTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("paid_term_date"));
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value == "PatientSpecificReport" || document.getElementById("<%= hfCallingProgram.ClientID %>").value == "RiskPoolClaimsReport") {
                    $find("<%= rcbPatientName.ClientID %>").clearSelection();
                    $find("<%= rcbPatientName.ClientID %>").get_items().clear();
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }
            }
        }

        function rcbGroupNum_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbGrpName.ClientID %>").set_value("");
                $find("<%= rdiIncEffDate.ClientID %>").set_value("");
                $find("<%= rdiIncTermDate.ClientID %>").set_value("");
                $find("<%= rdiPaidEffDate.ClientID %>").set_value("");
                $find("<%= rdiPaidTermDate.ClientID %>").set_value("");
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value != "PatientSpecificReport" && document.getElementById("<%= hfCallingProgram.ClientID %>").value != "RiskPoolPremiumReport") {
                    $find("<%= rtbLastRunBy.ClientID %>").set_value("");
                    $find("<%= rdiLastRunDate.ClientID %>").set_value("");
                }
                if (document.getElementById("<%= hfCallingProgram.ClientID %>").value == "PatientSpecificReport" || document.getElementById("<%= hfCallingProgram.ClientID %>").value == "RiskPoolClaimsReport") {
                    $find("<%= rcbPatientName.ClientID %>").clearSelection();
                    $find("<%= rcbPatientName.ClientID %>").get_items().clear();
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbMemberID.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }
                document.getElementById("<%= hfRagID.ClientID %>").value = "";
            }
        }

        function rcbGroupNum_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["TryID"] = document.getElementById("<%= hfTryID.ClientID %>").value;
            args.get_context()["PageName"] = document.getElementById("<%= hfCallingProgram.ClientID %>").value;
        }

        function RadComboBox_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbPatientName_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["RagID"] = document.getElementById("<%= hfRagID.ClientID %>").value;
        }

        function rcbPatientName_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                $find("<%= rtbSSN.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("ssn"));
                $find("<%= rtbMemberID.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("member_id"));
                document.getElementById("<%= hfPtyID.ClientID %>").value = sender.get_value();
            }
        }

        function rcbPatientName_OnClientDropDownOpening(sender, args) {
            if ($find(sender.get_id().replace("rcbPatientName", "rcbGroupNum")).get_value() == "") {
                alert("Please select the Group Num");
                sender.clearSelection();
                args.set_cancel(true);
            }
        }

        function rcbPatientName_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbSSN.ClientID %>").set_value("");
                $find("<%= rtbMemberID.ClientID %>").set_value("");
                document.getElementById("<%= hfPtyID.ClientID %>").value = "";
            }
        }
          
    </script>
</telerik:RadScriptBlock>
<table id="tblReinsuranceReport" runat="server">
    <tr>
        <td>
            <table id="tblRecalculate" runat="server">
                <tr>
                    <td valign="top" style="width: 200px">
                        <asp:CheckBox ID="chkRecalucate" runat="server" Checked="true" Text="Recalculate before reporting?"
                            ToolTip="Re-Calculate before running the Report" TabIndex="1" />
                    </td>
                    <td valign="top" width="70px">
                        <asp:Label ID="lblAsOfDate" runat="server" Text="As Of Date"></asp:Label>
                    </td>
                    <td valign="top" align="left">
                        <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px" MinDate="1800-01-01"
                            MaxDate="3000-01-01">
                            <DateInput ID="diAsOfDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvAsOfDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ControlToValidate="rdpAsOfDate"
                            ErrorMessage="Please select As Of Date" Display="Dynamic" ForeColor="Red" ValidationGroup="valAggregate"></asp:RequiredFieldValidator>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<fieldset>
    <legend>
        <asp:Label ID="lblTreatyHeading" runat="server" Text="Treaty"></asp:Label>
    </legend>
    <table>
        <tr>
            <td valign="top" style="width: 133px; padding-left: 10px">
                <asp:Label ID="lblCarrierName" runat="server" Text="Carrier Name"></asp:Label>
            </td>
            <td valign="top" style="width: 290px">
                <telerik:RadComboBox ID="rcbCarrier" runat="server" MarkFirstMatch="true" DataTextField="carrier"
                    DataValueField="try_id" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                    OnClientKeyPressing="RadComboBox_OnClientKeyPressing" OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed"
                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                    DropDownWidth="750px" TabIndex="3" Width="260px" OnClientItemsRequested="RadComboBox_OnClientItemsRequested"
                    OnClientItemsRequesting="rcbCarrier_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged">
                    <WebServiceSettings Path="../wsReinsurance.asmx" Method="GetCarrierName">
                    </WebServiceSettings>
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td style="width: 300px;" align="left" valign="top">
                                    <asp:Label ID="lblCarrierH" runat="server" Text="Carrier"></asp:Label>
                                </td>
                                <td style="width: 200px;" align="left" valign="top">
                                    <asp:Label ID="lblDescH" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td style="width: 100px;" align="left" valign="top">
                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </HeaderTemplate>
                    <ClientItemTemplate>
                    <table>
                        <tr>
                            <td valign="top" align="left" style="width: 300px;">
                                #= Text #
                             </td>
                            <td valign="top" align="left" style="width: 200px;">
                                #= Attributes.description # 
                            </td>  
                            <td valign="top" align="left" style="width: 100px;">
                                #= Attributes.effective_date # 
                            </td> 
                            <td valign="top" align="left">
                                #= Attributes.termination_date # 
                            </td>                                                                         
                        </tr>
                    </table>
                    </ClientItemTemplate>
                </telerik:RadComboBox>
            </td>
            <td style="width: 60px" align="left" valign="top">
                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 10px">
                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiEffDate" runat="server" ReadOnly="true" DateFormat="MM-dd-yyyy"
                    Width="75px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
            <td valign="top" style="width: 90px">
                <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiTermDate" runat="server" ReadOnly="true" DateFormat="MM-dd-yyyy"
                    Width="75px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
        </tr>
    </table>
</fieldset>
<fieldset>
    <legend>
        <asp:Label ID="lblReInsAgree" runat="server" Text="Reinsurance Agreement"></asp:Label>
    </legend>
    <table>
        <tr>
            <td valign="top" style="width: 133px; padding-left: 10px">
                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadComboBox ID="rcbGroupNum" runat="server" EnableLoadOnDemand="true" DropDownWidth="850px"
                    DataTextField="grp_num" Width="100px" MarkFirstMatch="true" HighlightTemplatedItems="true"
                    DataValueField="rag_id" OnClientKeyPressing="RadComboBox_OnClientKeyPressing"
                    OnClientDropDownOpening="rcbGroupNum_OnClientDropDownOpening" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                    Filter="StartsWith" OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed"
                    OnClientItemsRequested="RadComboBox_OnClientItemsRequested" TabIndex="4" OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged"
                    ChangeTextOnKeyBoardNavigation="true">
                    <WebServiceSettings Path="../wsReinsurance.asmx" Method="GetReInsGroups">
                    </WebServiceSettings>
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td valign="top" style="width: 100px;" align="left">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td valign="top" style="width: 300px;" align="left">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top" style="width: 120px;" align="left">
                                    <asp:Label ID="lblInEffDate" runat="server" Text="Incurred Effective"></asp:Label>
                                </td>
                                <td valign="top" style="width: 100px;" align="left">
                                    <asp:Label ID="lblInTermDate" runat="server" Text="Incurred Term"></asp:Label>
                                </td>
                                <td valign="top" style="width: 100px;" align="left">
                                    <asp:Label ID="lblPaidEffDate" runat="server" Text="Paid Effective"></asp:Label>
                                </td>
                                <td valign="top" align="left">
                                    <asp:Label ID="lblPaidTermDate" runat="server" Text="Paid Term"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </HeaderTemplate>
                    <ClientItemTemplate>
                    <table>
                        <tr>
                            <td valign="top" align="left" style="width: 100px;">
                                #= Text #
                            </td>
                            <td valign="top" align="left" style="width: 300px;">
                                #= Attributes.name # 
                            </td>  
                            <td valign="top" align="left" style="width: 120px;">
                                #= Attributes.incurred_effective_date # 
                            </td> 
                            <td valign="top" align="left" style="width: 100px;">
                                #= Attributes.incurred_term_date # 
                            </td> 
                            <td valign="top" align="left" style="width: 100px;">
                                #= Attributes.paid_effective_date # 
                            </td> 
                            <td valign="top" align="left">
                                #= Attributes.paid_term_date # 
                            </td> 
                        </tr>
                    </table>
                    </ClientItemTemplate>
                </telerik:RadComboBox>
            </td>
            <td valign="top" style="width: 90px">
                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 10px">
                <asp:Label ID="lblIncEffDate" runat="server" Text="Inc Eff Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiIncEffDate" runat="server" DateFormat="MM-dd-yyyy" Width="75px"
                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
            <td valign="top">
                <asp:Label ID="lblIncTermDate" runat="server" Text="Inc Term Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiIncTermDate" runat="server" DateFormat="MM-dd-yyyy"
                    Width="75px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 10px">
                <asp:Label ID="lblPaidEffDate" runat="server" Text="Paid Eff Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiPaidEffDate" runat="server" DateFormat="MM-dd-yyyy"
                    Width="75px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
            <td valign="top" style="width: 90px">
                <asp:Label ID="lblPaidTermDate" runat="server" Text="Paid Term Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiPaidTermDate" runat="server" DateFormat="MM-dd-yyyy"
                    Width="75px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 10px">
                <asp:Label ID="lblLastRunBy" runat="server" Text="Last Run By"></asp:Label>
            </td>
            <td valign="top" style="width: 290px">
                <telerik:RadTextBox ID="rtbLastRunBy" runat="server" Width="260px" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                </telerik:RadTextBox>
            </td>
            <td valign="top">
                <asp:Label ID="lblLasRunDate" runat="server" Text="Last Run Date"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDateInput ID="rdiLastRunDate" runat="server" DateFormat="MM-dd-yyyy"
                    Width="75px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadDateInput>
            </td>
        </tr>
    </table>
</fieldset>
<fieldset id="fsPatient" runat="server">
    <legend>
        <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
    </legend>
    <table id="tblPatient" runat="server">
        <tr>
            <td valign="top" style="width: 133px; padding-left: 10px">
                <asp:Label ID="lblPatientName" runat="server" Text="Patient Name"></asp:Label>
            </td>
            <td valign="top" style="width:290px">
                <telerik:RadComboBox ID="rcbPatientName" runat="server" DropDownWidth="750px" Width="263px"
                    DataTextField="name" DataValueField="ptyid" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                    AppendDataBoundItems="true" TabIndex="5" MarkFirstMatch="true" 
                    OnClientKeyPressing="RadComboBox_OnClientKeyPressing" OnClientItemsRequesting="rcbPatientName_OnClientItemsRequesting"
                    OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownOpening="rcbPatientName_OnClientDropDownOpening"
                    OnClientSelectedIndexChanged="rcbPatientName_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPatientName_OnClientDropDownClosed">
                    <WebServiceSettings Path="../wsReinsurance.asmx" Method="GetReInsParties">
                    </WebServiceSettings>
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td valign="top" align="left" style="width: 250px">
                                    <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top" align="left" style="width: 150px">
                                    <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td style="vertical-align: top; width: 150px; text-align: left">
                                    <asp:Label ID="lblHdrMemberID" runat="server" Text="Member ID"></asp:Label>
                                </td>
                                <td valign="top" align="left" style="width: 100px">
                                    <asp:Label ID="lblHdrDOB" runat="server" Text="DOB"></asp:Label>
                                </td>
                                <td valign="top" align="left">
                                    <asp:Label ID="lblHdrGender" runat="server" Text="Gender"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </HeaderTemplate>
                    <ClientItemTemplate>
                    <table>
                        <tr>
                            <td valign="top" align="left" style="width: 250px">
                                #= Text #
                            </td>
                            <td valign="top" align="left" style="width: 150px">
                                #= Attributes.ssn #
                            </td>
                            <td valign="top" align="left" style="width: 150px">
                                #= Attributes.member_id #
                            </td>
                            <td valign="top" align="left" style="width: 100px">
                                #= Attributes.dob #
                            </td>
                            <td valign="top" align="left">
                                #= Attributes.gender #
                            </td>                            
                        </tr>
                    </table>
                    </ClientItemTemplate>
                </telerik:RadComboBox>
            </td>
        </tr>
        <tr>
            <td valign="top" style="padding-left: 10px">
                <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
            </td>
            <td valign="top">
                <telerik:RadTextBox ID="rtbSSN" runat="server" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                </telerik:RadTextBox>
            </td>
            <td style="vertical-align:middle; width:90px">
                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
            </td>
            <td style="vertical-align:top;">
                <telerik:RadTextBox ID="rtbMemberID" runat="server" Width="120px" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                </telerik:RadTextBox>
            </td>
        </tr>
    </table>
</fieldset>
<table id="tblShow" runat="server">
    <tr>
        <td valign="top">
            <asp:CheckBox ID="chkShowOnly" runat="server" Text="Show Only Un-Filed Claims?" TabIndex="6" />
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <asp:HiddenField ID="hfTryID" runat="server" />
            <asp:HiddenField ID="hfRagID" runat="server" />
            <asp:HiddenField ID="hfCallingProgram" runat="server" />
            <asp:HiddenField ID="hfPtyID" runat="server" />
        </td>
    </tr>
</table>
