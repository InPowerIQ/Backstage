<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Confinements.aspx.vb" Inherits="Claims_Confinements" %>

<%@ Register Src="~/Tools/ucConfinements.ascx" TagName="ucConfinements" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartyTypeSearch.ascx" TagName="ucPartyTypeSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmConfinements" runat="server" defaultbutton="btnDummyClaimQuery">
    <telerik:RadScriptManager ID="rsmConfinements" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrecert" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramConfinements" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblConfinements">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblConfinements" LoadingPanelID="ralpConfinements" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbConfinements" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            // Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }
            function imgFind_OnClientClick(sender) {
                ucConfinementsSearch();
                return false;
            }

            function ucConfinementSearchReturn(conf_id, Patient_pty_id, PtyName, FullName) {
                document.getElementById("<%= HfConfid.ClientID %>").value = conf_id;
                document.getElementById("<%= hfConfPatientID.ClientID %>").value = Patient_pty_id;
                document.getElementById("<%= HfPtyName.ClientID %>").value = FullName
                document.getElementById("<%= btnSelcon.ClientID %>").click();
            }

            function imgPartysearch_OnClientClicked(sender) {
                ucPartyTypeSearch("Accident");
                return false;
            }
            function ReturnSelectedParty(selPtyID, fid_ssn, lastName, firstName, MiddleInitial, birth_date, gender, maritalStatus, pty_name, member_id) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = selPtyID;
                $telerik.findControl($find("rdfConfinements").get_element().parentElement, "rcbPatientSSN").set_text(fid_ssn);
                $telerik.findControl($find("rdfConfinements").get_element().parentElement, "rtbPatientName").set_value(pty_name);
                $telerik.findControl($find("rdfConfinements").get_element().parentElement, "rtbMemberID").set_value(member_id);
                document.getElementById("<%= hfConfPatientID.ClientID %>").value = selPtyID
                document.getElementById("<%= btnSelPty.ClientID %>").click();
            }
            function rcbPatientSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }
            function rcbPatientSSN_OnClientItemsRequested(sender, args) {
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

            function rcbPatientSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbPatientName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("PtyName"));
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbMemberID")).set_value(sender.get_selectedItem().get_attributes().getAttribute("member_id"));
                    document.getElementById("<%= hfConfPatientID.clientID%>").value = sender.get_value();
                }
            }

            function confinements_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbPatientSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbPatientName")).set_value("");
                    $find(sender.get_id().replace("rcbPatientSSN", "rtbMemberID")).set_value("");
                    document.getElementById("<%= hfConfPatientID.clientID%>").value = "";
                }
            }
            function RestrictEnterKey(sender, args) {
                if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                    args.set_cancel(true);
                }
            }
            function Save_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgConfinements")) {
                    Page_BlockSubmit = false;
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
            function rbtnDelete_OnClientClicking(sender, args) {
                if (!confirm("Are you sure you want to delete this Confinement?") == true) {
                    args.set_cancel(true);
                }
            }
            function btnDummyClaimQuery_OnClientClick(sender) {
                return false;
            }
        </script>
    </telerik:RadScriptBlock>
    <asp:HiddenField ID="hfSelPtyID" runat="server" />
    <table id="tblConfinements" runat="server" style="table-layout: fixed;">
        <tr>
            <td>
                <asp:Button ID="btnDummyClaimQuery" runat="server" OnClientClick="return btnDummyClaimQuery_OnClientClick(this)"
                    Style="display: none;" />
                <telerik:RadDataForm ID="rdfConfinements" runat="server" DataKeyNames="CONF_ID, PATIENT_PTY_ID"
                    DataSourceCount="0" DataSourceID="edsConfinements">
                    <ItemTemplate>
                    </ItemTemplate>
                    <InsertItemTemplate>
                        <table>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="width: 22px;">
                                                <asp:ImageButton ID="imgFind" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                                    TabIndex="1" Height="18px" OnClientClick="return imgFind_OnClientClick(this)" />
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblPatientSSN" runat="server" Text="Patient"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbPatientSSN" runat="server" AppendDataBoundItems="true"
                                                    EmptyMessage="Select" MarkFirstMatch="true" Width="110px" DropDownWidth="570px"
                                                    DataTextField="fid_ssn" HighlightTemplatedItems="true" TabIndex="2" AutoPostBack="true"
                                                    Filter="StartsWith" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPatientSSN_OnClientItemsRequesting"
                                                    OnSelectedIndexChanged="rcbPatientSSN_OnSelectedIndexChanged" OnClientItemsRequested="rcbPatientSSN_OnClientItemsRequested"
                                                    OnClientSelectedIndexChanged="rcbPatientSSN_OnClientSelectedIndexChanged" OnClientKeyPressing="confinements_OnClientKeyPressing"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbPatientSSN_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px;">
                                                                    <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblMemberId" runat="server" Text="Member ID">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 170px;">
                                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 60px;">
                                                                    <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;">
                                                                               #= Text #
                                                                         </td>
                                                                         <td align="left" style="width: 100px;">
                                                                               #= Attributes.member_id #
                                                                         </td>
                                                                             <td align="left" style="width: 170px;" >
                                                                                   #= Attributes.PtyName #     
                                                                                  </td>
                                                                                  <td align="left" style="width: 100px;" >
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                   <td align="left" style="width: 60px;" >
                                                                                   #= Attributes.gender #     
                                                                                   <td>
                                                                              </tr>
                                                                                        </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPatientSSN">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblManPatientSSN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                            <td style="width: 40px;">
                                                <asp:ImageButton ID="ibPartysearch" runat="server" text="Find" autopostback="true"
                                                    ToolTip="Find" ImageUrl="~/Picture/FindImage.jpg" Width="18px" OnClientClick="return imgPartysearch_OnClientClicked(this)" />
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbPatientName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>                                            
                                            </td>
                                            <td>
                                                &nbsp;&nbsp; <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td>
                                                &nbsp;&nbsp; <telerik:RadTextBox ID="rtbMemberID" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" runat="server" ReadOnly="true"></telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="width: 22px;">
                                            </td>
                                            <td colspan="2">
                                                <asp:RequiredFieldValidator ID="rfvPatientSSN" runat="server" ControlToValidate="rcbPatientSSN"
                                                    ErrorMessage="Please select  Patient SSN" ForeColor="Red" ValidationGroup="vgConfinements"
                                                    Font-Size="Small" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 40px;">
                                            </td>
                                            <td>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="width: 22px;">
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblConfCode" runat="server" Text="Conf Code"></asp:Label>
                                            </td>
                                            <td style="width: 50px;">
                                                <telerik:RadTextBox ID="rtbConfCode" runat="server" Width="40px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblAdmissionDate" runat="server" Text="Admission Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpAdmissionDate" runat="server" DbSelectedDate='<%# Bind("ADMISSION_DATE") %>'
                                                    Width="100px">
                                                    <DateInput ID="diAdmissionDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManAdmissionDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblDischargeDate" runat="server" Text="Discharge Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpDischargeDate" runat="server" DbSelectedDate='<%# Bind("DISCHARGE_DATE") %>'
                                                    Width="100px">
                                                    <DateInput ID="diDischargeDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManDischargeDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="width: 22px;">
                                            </td>
                                            <td style="width: 80px;">
                                            </td>
                                            <td style="width: 50px;">
                                            </td>
                                            <td colspan="2">
                                                <asp:RequiredFieldValidator ID="rfvAdmissionDate" runat="server" ControlToValidate="rdpAdmissionDate"
                                                    ErrorMessage="Please enter Admission  Date" ForeColor="Red" ValidationGroup="vgConfinements"
                                                    Display="Dynamic" Font-Size="Small"></asp:RequiredFieldValidator>
                                            </td>
                                            <td colspan="2">
                                                <asp:RequiredFieldValidator ID="rfvDischargeDate" runat="server" ControlToValidate="rdpDischargeDate"
                                                    ErrorMessage="Please enter Discharge Date" ForeColor="Red" ValidationGroup="vgConfinements"
                                                    Display="Dynamic" Font-Size="Small"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="width: 22px;">
                                            </td>
                                            <td style="width: 80px;">
                                            </td>
                                            <td style="width: 50px;">
                                            </td>
                                            <td colspan="4">
                                                <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpAdmissionDate"
                                                    ControlToValidate="rdpDischargeDate" Operator="GreaterThanEqual" Type="Date"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Admisssion date must be greater than  or equal to Discharge date"
                                                    ValidationGroup="vgConfinements">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 22px;">
                                                    </td>
                                                    <td style="width: 80px; vertical-align: text-top">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" TextMode="MultiLine" Columns="67"
                                                            MaxLength="60" Rows="3" Style="text-transform: uppercase" Width="470px" Text='<%# Bind("DESCRIPTION") %>'
                                                            TabIndex="5">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 22px;">
                                                    </td>
                                                    <td style="width: 80px;">
                                                        <asp:Label ID="lblPreCert" runat="server" Text="Pre-Cert"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px;">
                                                        <telerik:RadComboBox ID="rcbPrecert" runat="server" AppendDataBoundItems="true" Width="120px"
                                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                            DropDownWidth="550px" TabIndex="6" DataSourceID="edsPrecert" AutoPostBack="false"
                                                            MarkFirstMatch="true" DataTextField="PRE_CERT_CODE" DataValueField="PRE_CERT_ID"
                                                            Filter="StartsWith" Height="100" EmptyMessage="Select" OnClientKeyPressing="confinements_OnClientKeyPressing">
                                                            <HeaderTemplate>
                                                                <table style="width: 500px">
                                                                    <tr>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderAuthDate" runat="server" Text="Sch Auth Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderSurgDate" runat="server" Text=" Sch Surg Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table style="width: 500px">
                                                                    <tr>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemCode" runat="server" SkinID="NoBold" Text='<%#Eval("PRE_CERT_CODE")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemAuthDate" runat="server" SkinID="NoBold" Text='<%#Eval("SCH_AUTH_DATE","{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemSurgDate" runat="server" SkinID="NoBold" Text='<%#Eval("SCH_SURGERY_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblItemDesc" runat="server" SkinID="NoBold" Text='<%#Eval("DESCRIPTION")%>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblManPrecert" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </td>
                                                    <td style="width: 50px;">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDate" runat="server" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 22px;">
                                                    </td>
                                                    <td style="width: 150px;" colspan="2">
                                                        <asp:RequiredFieldValidator ID="rfvPrecert" runat="server" ControlToValidate="rcbPrecert"
                                                            ErrorMessage="Please select Precert Code" ForeColor="Red" ValidationGroup="vgConfinements"
                                                            Display="Dynamic" Font-Size="Small"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 50px;">
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 22px;">
                                                    </td>
                                                    <td style="width: 80px;">
                                                        <asp:Label ID="lblHospital" runat="server" Text="Hospital"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px;">
                                                        <telerik:RadTextBox ID="rtbHospital" runat="server" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbFacilityPtyName" runat="server" Width="315px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <tr>
                                                <td>
                                                    <table align="center">
                                                        <tr id="trInsert" runat="server">
                                                            <td align="center">
                                                                <telerik:RadButton ID="rbtnSave" runat="server" Text="Save" TabIndex="7" ValidationGroup="vgConfinements"
                                                                    CommandName="PerformInsert" OnClientClicking="Save_OnClientClicking">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnCancel" runat="server" Text="Cancel" TabIndex="8" CommandName="Cancel">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </td>
                                    </tr>
                        </table>
                    </InsertItemTemplate>
                    <EditItemTemplate>
                        <table>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="width: 45px;">
                                                <asp:ImageButton ID="imgFind" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                                    Height="18px" OnClientClick="return imgFind_OnClientClick(this)" />
                                                <asp:ImageButton ID="ibAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" ToolTip="Insert" />
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblPatientSSN" runat="server" Text="Patient"></asp:Label>
                                            </td>
                                            <td style="width: 155px;">
                                                <telerik:RadTextBox ID="rtbPatientSSN" runat="server" Text='<%# Eval("PARTIES.FID_SSN") %>'
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true" Width="130px">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbPatientName" runat="server" Width="310px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                &nbsp;&nbsp; <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td>
                                                &nbsp;&nbsp; <telerik:RadTextBox ID="rtbMemberID" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Text='<%# Eval("PARTIES.MEMBER_ID") %>' ReadOnly="true"></telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td style="width: 45px;">
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblConfCode" runat="server" Text="Conf Code"></asp:Label>
                                            </td>
                                            <td style="width: 50px;">
                                                <telerik:RadTextBox ID="rtbConfCode" runat="server" Width="40px" Text='<%# Eval("CONF_CODE") %>'
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblAdmissionDate" runat="server" Text="Admission Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpAdmissionDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("ADMISSION_DATE") %>'>
                                                    <DateInput ID="diAdmissionDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManAdmissionDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblDischargeDate" runat="server" Text="Discharge Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpDischargeDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("DISCHARGE_DATE") %>'>
                                                    <DateInput ID="diDischargeDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManDischargeDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="width: 45px;">
                                            </td>
                                            <td style="width: 80px;">
                                            </td>
                                            <td style="width: 50px;">
                                            </td>
                                            <td colspan="2">
                                                <asp:RequiredFieldValidator ID="rfvAdmissionDate" runat="server" ControlToValidate="rdpAdmissionDate"
                                                    ErrorMessage="Please enter Admission  Date" ForeColor="Red" ValidationGroup="vgConfinements"
                                                    Display="Dynamic" Font-Size="Small"></asp:RequiredFieldValidator>
                                            </td>
                                            <td colspan="2">
                                                <asp:RequiredFieldValidator ID="rfvDischargeDate" runat="server" ControlToValidate="rdpDischargeDate"
                                                    ErrorMessage="Please enter Discharge  Date" ForeColor="Red" ValidationGroup="vgConfinements"
                                                    Display="Dynamic" Font-Size="Small"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="width: 45px;">
                                            </td>
                                            <td style="width: 80px;">
                                            </td>
                                            <td style="width: 50px;">
                                            </td>
                                            <td colspan="4">
                                                <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpAdmissionDate"
                                                    ControlToValidate="rdpDischargeDate" Operator="GreaterThanEqual" Type="Date"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Admisssion date must be greater than or equal to Discharge date"
                                                    ValidationGroup="vgConfinements">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 45px;">
                                                    </td>
                                                    <td style="width: 80px; vertical-align: text-top">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" TextMode="MultiLine" Columns="67"
                                                            MaxLength="60" Rows="3" Style="text-transform: uppercase" Text='<%# Bind("DESCRIPTION") %>'
                                                            TabIndex="3" Width="470px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 45px;">
                                                    </td>
                                                    <td style="width: 80px;">
                                                        <asp:Label ID="lblPreCert" runat="server" Text="Pre-Cert"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbPrecert" runat="server" AppendDataBoundItems="true" Width="120px"
                                                            DropDownWidth="600px" HighlightTemplatedItems="true" TabIndex="4" DataSourceID="edsPrecert"
                                                            AutoPostBack="false" MarkFirstMatch="true" DataTextField="PRE_CERT_CODE" DataValueField="PRE_CERT_ID"
                                                            Filter="StartsWith" Height="100" SelectedValue='<%# Bind("PRE_CERT_ID") %>' ChangeTextOnKeyBoardNavigation="true">
                                                            <HeaderTemplate>
                                                                <table style="width: 500px">
                                                                    <tr>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderCode" runat="server" Text="Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderAuthDate" runat="server" Text="Sch Auth Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHeaderSurgDate" runat="server" Text=" Sch Surg Date"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px;" align="left">
                                                                            <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table style="width: 500px">
                                                                    <tr>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemCode" runat="server" SkinID="NoBold" Text='<%#Eval("PRE_CERT_CODE")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemAuthDate" runat="server" SkinID="NoBold" Text='<%#Eval("SCH_AUTH_DATE","{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 100px;">
                                                                            <asp:Label ID="lblItemSurgDate" runat="server" SkinID="NoBold" Text='<%#Eval("SCH_SURGERY_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </td>
                                                                        <td style="width: 200px;">
                                                                            <asp:Label ID="lblItemDesc" runat="server" SkinID="NoBold" Text='<%#Eval("DESCRIPTION")%>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblManPrecert" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    </td>
                                                    <td style="width: 25px;">
                                                    </td>
                                                    <td style="width: 40px;">
                                                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDate" runat="server" Width="100px" Text='<%# Eval("PRE_CERTS.PRE_CERT_DATE", "{0:MM-dd-yyyy}") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 45px;">
                                                    </td>
                                                    <td colspan="2">
                                                        <asp:RequiredFieldValidator ID="rfvPrecert" runat="server" ControlToValidate="rcbPrecert"
                                                            ErrorMessage="Please select Precert  Code" ForeColor="Red" ValidationGroup="vgConfinements"
                                                            Font-Size="Small" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 25px;">
                                                    </td>
                                                    <td style="width: 40px;">
                                                    </td>
                                                    <td>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="width: 45px;">
                                                    </td>
                                                    <td style="width: 80px;">
                                                        <asp:Label ID="lblHospital" runat="server" Text="Hospital"></asp:Label>
                                                    </td>
                                                    <td style="width: 150px;">
                                                        <telerik:RadTextBox ID="rtbHospital" runat="server" Width="120px" Text='<%# Eval("PRE_CERTS.PARTIES.FID_SSN") %>'
                                                            ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbFacilityPtyName" runat="server" Width="315px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Eval("PRE_CERTS.PARTIES.NAME") %>'>
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <tr>
                                                <td>
                                                    <table align="center" style="padding-left: 12px;">
                                                        <tr id="trUpdate" runat="server">
                                                            <td align="center">
                                                                <telerik:RadButton ID="rbtnUpdate" runat="server" Text="Update" ValidationGroup="vgConfinements"
                                                                    CommandName="Update" TabIndex="6" OnClientClicking="Save_OnClientClicking">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnUpdateCancel" runat="server" Text="Cancel" TabIndex="7">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnDelete" runat="server" Text="Delete" TabIndex="8" CommandName="Delete"
                                                                    OnClientClicking="rbtnDelete_OnClientClicking">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                        </table>
                    </EditItemTemplate>
                </telerik:RadDataForm>
                <asp:EntityDataSource ID="edsConfinements" runat="server" ConnectionString="name=ClaimPrecertEntities"
                    DefaultContainerName="ClaimPrecertEntities" EnableDelete="True" EnableFlattening="False"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="CONFINEMENTS" Include="PARTIES, PRE_CERTS, PRE_CERTS.PARTIES">
                    <InsertParameters>
                        <asp:Parameter Name="PATIENT_PTY_ID" DbType="Int32" />
                        <asp:Parameter Name="PRE_CERT_ID" DbType="Int32" />
                        <asp:Parameter Name="CONF_CODE" DbType="String" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="PATIENT_PTY_ID" DbType="Int32" />
                    </UpdateParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsPrecert" runat="server" ConnectionString="name=ClaimPrecertEntities"
                    DefaultContainerName="ClaimPrecertEntities" EnableDelete="True" EnableFlattening="False"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_CERTS">
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnSelcon" runat="server" Style="display: none;" />
            </td>
        </tr>
        <tr>
            <td>
                <uc:ucConfinements ID="ucConfinements" runat="server">
                </uc:ucConfinements>
                <uc:ucPartyTypeSearch ID="ucPartyTypeSearch" runat="server" />
                <asp:Button ID="btnSelPty" runat="server" Style="display: none;" />
                <asp:HiddenField ID="hfConfPatientID" runat="server" />
                <asp:HiddenField ID="HfConfid" runat="server" />
                <asp:HiddenField ID="HfPtyName" runat="server" Value="" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
