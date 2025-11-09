<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewStudents.aspx.vb" Inherits="PM_ViewStudents" %>

<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="SelectStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfoClient.ascx" TagName="ucInsuranceInfoClient" TagPrefix="UC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html>
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formViewStudent" runat="server">
        <telerik:RadScriptManager ID="rsmViewStudent" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewStudent" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewStudent" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewStudents">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewStudents" LoadingPanelID="ralpViewStudent" />
                        <telerik:AjaxUpdatedControl ControlID="lblErrMsg" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewStudent" runat="server">
            <script type="text/javascript">
                var browserWinHeight = "", browserWinWidth = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ibSearchCustomer_OnClientClick(sender) {
                    ucSelectStudents("");
                    return false;
                }

                function ucSelectedStudentDetails(SelStuID) {
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = "";
                    document.getElementById("<%= hfSelGrpID.ClientID %>").value = "";
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = SelStuID;
                    document.getElementById("<%= btnSelStudent.ClientID %>").click();
                    return false;
                }

                function ucSelStudentWindowClose() {
                }

                function imgBtnInsurance_OnClientClick(sender, args) {
                    if ($find("<%= rtbStudentID.ClientID %>").get_value() == "") {
                        alert("Please select Student");
                        return false;
                    }
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfAddInsurance").value = "No";
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfSelectedGrpID").value = document.getElementById("<%= hfSelGrpID.ClientID %>").value;
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentid").value = document.getElementById("<%= hfSelStuID.ClientID %>").value;
                    $find("<%= rwStudentInsurance.ClientID%>").show();
                    $find("<%= rwStudentInsurance.ClientID%>").center();
                    ucInsuranceInfoClient_ClientLoad();
                    return false;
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

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                        args.set_cancel(true);
                    }
                }

                function ViewStudentsbrowserWinHeight() {
                    browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                }

                function rwStudentInsurance_OnClientShow(sender, args) {
                    sender.set_title("Student Insurance - " + " " + "Name : " + $find("<%= rtbLastName.ClientID %>").get_value() + " , " + $find("<%= rtbFirstName.ClientID %>").get_value() + " " + " / " + "DOB : " + $find("<%= rtbDOB.ClientID %>").get_value());
                    ViewStudentsbrowserWinHeight();
                    $find("<%= rwStudentInsurance.ClientID%>").set_width(browserWinWidth - 95);
                    $find("<%= rwStudentInsurance.ClientID%>").set_height(browserWinHeight - 60);
                    return false;
                }

                function CheckBox_OnKeyDown(sender, args) {
                    return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                }

                function rwStudentInsurance_OnClientClose() {
                    document.getElementById("<%= btnSelStudent.ClientID %>").click();
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfSelectedGrpID").value = "";
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentid").value = "";

                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblViewStudents" runat="server">
                <tr style="padding-left: 4px;">
                    <td>
                        <asp:Label ID="lblStudId" runat="server" Text="Student ID :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbStudentID" Width="240px" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                        </telerik:RadTextBox>
                        <asp:ImageButton ID="ibSearchCustomer" runat="server" ImageUrl="~/Picture/FindImage.jpg" TabIndex="2"
                            Style="vertical-align: middle;" Width="18px" OnClientClick="return ibSearchCustomer_OnClientClick(this);" />
                        <asp:ImageButton ID="imgBtnInsurance" runat="server" ImageUrl="~/Picture/InsuranceIcon.png" TabIndex="3" ToolTip="Insurance"
                            Style="vertical-align: middle;" Width="20px" OnClientClick="return imgBtnInsurance_OnClientClick(this);" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblGrpName" runat="server" Text="Group Name :">
                        </asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="240px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblEmail" runat="server" Text="Email :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbEmail" runat="server" Width="240px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblFirstName" runat="server" Text="First Name :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="240px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblMiddleIni" runat="server" Text="Middle Initial :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbMiddleInitial" runat="server" Width="240px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="7">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblLastName" runat="server" Text="Last Name :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbLastName" runat="server" Width="240px" TabIndex="8"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblSuffix" runat="server" Text="Suffix :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbSuffix" runat="server" Width="240px" TabIndex="9"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblDOB" runat="server" Text="Date of Birth :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbDOB" runat="server" Width="240px" TabIndex="10"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblSSN" runat="server" Text="SSN :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbSSN" runat="server" Width="240px" TabIndex="11"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblGender" runat="server" Text="Gender :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGender" runat="server" Width="240px" TabIndex="12"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbMaritalStatus" runat="server" Width="240px" TabIndex="13"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblEnrollDate" runat="server" Text="Enrollment Date :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbEnrollDate" runat="server" Width="240px" TabIndex="14"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblEnrollType" runat="server" Text="Enrollment Type :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbEnrollType" runat="server" Width="240px" TabIndex="15"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblSchoolofStudy" runat="server" Text="School of Study :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbSchoolofStudy" runat="server" Width="240px" TabIndex="16"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                            ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblOnCampusHousing" runat="server" Text="On Campus Housing :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbOnCampusHousing" runat="server" Width="240px" TabIndex="17"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblInternationalStudent" runat="server" Text="International Student :"></asp:Label>
                    </td>
                    <td>
                        <asp:CheckBox ID="chkInterFlag" runat="server" onclick="javascript:return false;"
                            AutoPostBack="false" Width="50px" TabIndex="18" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                    </td>
                    <td>
                        <asp:Label ID="lblClass" runat="server" Text="Class :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbClass" runat="server" Width="240px" TabIndex="19"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblAddress1" runat="server" Text="Address Line 1 :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAddress1" runat="server" Width="240px" TabIndex="20"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblAddress2" runat="server" Text="Address Line 2 :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAddress2" runat="server" Width="240px" TabIndex="21"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblCity" runat="server" Style="vertical-align: middle" Text="City :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" ReadOnly="true" TabIndex="22"
                            Width="240px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblState" runat="server" Style="vertical-align: middle" Text="State :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbState" runat="server" ReadOnly="true" TabIndex="23"
                            Width="240px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblZipCode" runat="server" Style="vertical-align: middle" Text="Zip :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbZipCode" runat="server" MaxLength="10" ReadOnly="true"
                            TabIndex="24" Width="240px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td></td>
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblHomePhoneNo" runat="server" Style="vertical-align: middle" Text="Home Phone :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbHomePhoneNo" runat="server" MaxLength="10" Width="240px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ReadOnly="true" TabIndex="25" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblMobilePhoneNo" runat="server" Style="vertical-align: middle" Text="Mobile Phone :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbMobilePhoneNo" runat="server" MaxLength="10" Width="240px" TabIndex="26"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblHCChartNumber" runat="server" Style="vertical-align: middle" Text="HC Chart Number :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbHCChartNumber" runat="server" MaxLength="30" Width="240px" TabIndex="27"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblPreferredProvider" runat="server" Style="vertical-align: middle"
                            Text="Preferred Provider :  "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbPreferredProvider" runat="server" MaxLength="30" Width="240px" TabIndex="28"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblHCNotes" runat="server" Style="vertical-align: top" Text="HC Notes :  "></asp:Label>
                    </td>
                    <td colspan="3">
                        <telerik:RadTextBox ID="rtbHCNotes" runat="server" Width="655px" TabIndex="29"
                            TextMode="MultiLine" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Button ID="btnSelStudent" runat="server" Style="display: none;" />
                        <asp:HiddenField ID="hfSelStuID" runat="server" />
                        <asp:HiddenField ID="hfSelGrpID" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="Table1" width="738px" runat="server">
                <tr align="center">
                    <td style="height: 30px">
                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwStudentInsurance" runat="server" Modal="true" VisibleStatusbar="false"
                            KeepInScreenBounds="true" Behaviors="Move, Close" Title="Insurance Info" Width="900px"
                            OnClientShow="rwStudentInsurance_OnClientShow" OnClientClose="rwStudentInsurance_OnClientClose" Height="600px">
                            <ContentTemplate>
                                <div id="divstudentIns" runat="server">
                                    <UC:ucInsuranceInfoClient ID="ucInsuranceInfoClient" runat="server" />
                                </div>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <UC:SelectStudent ID="ucSelectStudent" runat="server" />
        </div>
    </form>
</body>
</html>
